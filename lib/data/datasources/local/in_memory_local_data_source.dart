import '../../../domain/entities/app_user.dart';
import 'local_data_source.dart';

class InMemoryLocalDataSource implements LocalDataSource {
  AppUser? _user;

  @override
  Future<void> cacheUser(AppUser user) async {
    _user = user;
  }

  @override
  Future<AppUser?> readCachedUser() async => _user;

  @override
  Future<void> clearUser() async {
    _user = null;
  }
}
