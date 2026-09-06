import 'dart:async';

import 'package:daily_task_ai/domain/entities/app_user.dart';
import 'package:daily_task_ai/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._user});

  AppUser? _user;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> watchAuthState() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (password.length < 6) {
      throw Exception('Password too short');
    }
    _user = AppUser(id: 'user-1', email: email, displayName: 'Test');
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return signInWithEmail(email: email, password: password);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    _user = const AppUser(
      id: 'google-1',
      email: 'google@example.com',
      displayName: 'Google',
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> signInWithApple() async {
    _user = const AppUser(
      id: 'apple-1',
      email: 'apple@example.com',
      displayName: 'Apple',
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}
