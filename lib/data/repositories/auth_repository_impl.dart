import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/local_data_source.dart';
import '../datasources/remote/supabase_auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._remote, required this._local});

  final SupabaseAuthDataSource _remote;
  final LocalDataSource _local;

  @override
  Stream<AppUser?> watchAuthState() {
    return _remote.watchAuthState().asyncMap((user) async {
      if (user == null) {
        await _local.clearUser();
      } else {
        await _local.cacheUser(user);
      }
      return user;
    });
  }

  @override
  AppUser? get currentUser => _remote.currentUser;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(
      email: email,
      password: password,
    );
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signUpWithEmail(
      email: email,
      password: password,
    );
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<AppUser> signInWithApple() async {
    final user = await _remote.signInWithApple();
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _remote.signOut();
    await _local.clearUser();
  }
}
