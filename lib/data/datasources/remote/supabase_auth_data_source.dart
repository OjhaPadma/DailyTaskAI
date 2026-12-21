import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/env.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/app_user.dart';

class SupabaseAuthDataSource {
  SupabaseAuthDataSource(this._client);

  final SupabaseClient _client;

  Stream<AppUser?> watchAuthState() {
    return _client.auth.onAuthStateChange.map((event) {
      return _mapUser(event.session?.user);
    });
  }

  AppUser? get currentUser => _mapUser(_client.auth.currentUser);

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return _requireUser(response.user);
    });
  }

  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure(
          'Sign up succeeded but no session yet. Confirm your email if required.',
        );
      }
      if (response.session == null) {
        throw const AuthFailure(
          'Check your email to confirm your account before signing in.',
        );
      }
      return _requireUser(user);
    });
  }

  Future<AppUser> signInWithGoogle() {
    return _run(() async {
      if (Env.hasGoogleServerClientId) {
        return _signInWithGoogleNative();
      }
      return _signInWithOAuth(OAuthProvider.google);
    });
  }

  Future<AppUser> signInWithApple() {
    return _run(() async {
      final useNative = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
      if (useNative) {
        return _signInWithAppleNative();
      }
      return _signInWithOAuth(OAuthProvider.apple);
    });
  }

  Future<void> signOut() {
    return _run(() async {
      if (Env.hasGoogleServerClientId) {
        await GoogleSignIn().signOut();
      }
      await _client.auth.signOut();
    });
  }

  Future<AppUser> _signInWithGoogleNative() async {
    final googleSignIn = GoogleSignIn(
      serverClientId: Env.googleServerClientId,
      scopes: const ['email'],
    );
    final account = await googleSignIn.signIn();
    if (account == null) {
      throw const AuthFailure('Google sign-in was cancelled.');
    }
    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null) {
      throw const AuthFailure('Google sign-in did not return an ID token.');
    }
    final response = await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: auth.accessToken,
    );
    return _requireUser(response.user);
  }

  Future<AppUser> _signInWithAppleNative() async {
    final rawNonce = _generateRawNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final idToken = credential.identityToken;
    if (idToken == null) {
      throw const AuthFailure('Apple sign-in did not return an ID token.');
    }
    final response = await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
    return _requireUser(response.user);
  }

  Future<AppUser> _signInWithOAuth(OAuthProvider provider) async {
    final completer = Completer<AppUser>();
    late final StreamSubscription<AuthState> subscription;
    subscription = _client.auth.onAuthStateChange.listen((event) {
      final user = event.session?.user;
      if (user != null && !completer.isCompleted) {
        completer.complete(_requireUser(user));
      }
    });

    final launched = await _client.auth.signInWithOAuth(
      provider,
      redirectTo: Env.authRedirectUrl,
    );
    if (!launched) {
      await subscription.cancel();
      throw const AuthFailure('Could not open the sign-in page.');
    }

    try {
      return await completer.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () => throw const AuthFailure('Sign-in timed out.'),
      );
    } finally {
      await subscription.cancel();
    }
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Failure {
      rethrow;
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  AppUser _requireUser(User? user) {
    final mapped = _mapUser(user);
    if (mapped == null) {
      throw const AuthFailure('Authentication did not return a user.');
    }
    return mapped;
  }

  String _generateRawNonce({int length = 32}) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    final metadata = user.userMetadata;
    final name =
        metadata?['full_name'] as String? ??
        metadata?['name'] as String? ??
        metadata?['display_name'] as String?;
    return AppUser(id: user.id, email: user.email, displayName: name);
  }
}
