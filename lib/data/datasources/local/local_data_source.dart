import '../../../domain/entities/app_user.dart';

/// Local persistence abstraction. ObjectBox replaces the in-memory impl in M3.
abstract class LocalDataSource {
  Future<void> cacheUser(AppUser user);

  Future<AppUser?> readCachedUser();

  Future<void> clearUser();
}
