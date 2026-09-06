import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/local/in_memory_local_data_source.dart';
import '../../data/datasources/local/local_data_source.dart';
import '../../data/datasources/remote/supabase_auth_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_with_apple.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/watch_auth_state.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
SupabaseClient supabaseClient(SupabaseClientRef ref) =>
    Supabase.instance.client;

@Riverpod(keepAlive: true)
LocalDataSource localDataSource(LocalDataSourceRef ref) =>
    InMemoryLocalDataSource();

@Riverpod(keepAlive: true)
SupabaseAuthDataSource supabaseAuthDataSource(SupabaseAuthDataSourceRef ref) {
  return SupabaseAuthDataSource(ref.watch(supabaseClientProvider));
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(
    remote: ref.watch(supabaseAuthDataSourceProvider),
    local: ref.watch(localDataSourceProvider),
  );
}

@riverpod
SignInWithEmail signInWithEmail(SignInWithEmailRef ref) {
  return SignInWithEmail(ref.watch(authRepositoryProvider));
}

@riverpod
SignUpWithEmail signUpWithEmail(SignUpWithEmailRef ref) {
  return SignUpWithEmail(ref.watch(authRepositoryProvider));
}

@riverpod
SignInWithGoogle signInWithGoogle(SignInWithGoogleRef ref) {
  return SignInWithGoogle(ref.watch(authRepositoryProvider));
}

@riverpod
SignInWithApple signInWithAppleUseCase(SignInWithAppleUseCaseRef ref) {
  return SignInWithApple(ref.watch(authRepositoryProvider));
}

@riverpod
SignOut signOutUseCase(SignOutUseCaseRef ref) {
  return SignOut(ref.watch(authRepositoryProvider));
}

@riverpod
WatchAuthState watchAuthState(WatchAuthStateRef ref) {
  return WatchAuthState(ref.watch(authRepositoryProvider));
}

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AppUser?> build() async {
    final watch = ref.read(watchAuthStateProvider);
    final sub = watch().listen((user) {
      state = AsyncData(user);
    });
    ref.onDispose(sub.cancel);
    return ref.read(authRepositoryProvider).currentUser;
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(signInWithEmailProvider)
          .call(email: email, password: password),
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(signUpWithEmailProvider)
          .call(email: email, password: password),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(signInWithGoogleProvider).call(),
    );
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(signInWithAppleUseCaseProvider).call(),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(signOutUseCaseProvider).call();
      return null;
    });
  }
}
