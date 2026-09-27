import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../storage/local_storage.dart';
import '../models/user.dart';

class UserRepository {
  UserRepository(this._storage);

  static const _userKey = 'user';

  final LocalStorage _storage;

  User? getUser() {
    final json = _storage.getJson(_userKey);
    if (json == null) return null;
    return User.fromJson(json);
  }

  Future<void> saveUser(User user) => _storage.setJson(_userKey, user.toJson());

  Future<void> deleteUser() => _storage.remove(_userKey);
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(localStorageProvider)),
);
