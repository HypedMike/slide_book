import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';

/// Holds the current user in memory and keeps it in sync with local storage.
/// State is `null` when no user is saved.
class UserStore extends Notifier<User?> {
  UserRepository get _repository => ref.read(userRepositoryProvider);

  @override
  User? build() => ref.watch(userRepositoryProvider).getUser();

  Future<void> setUser(User user) async {
    await _repository.saveUser(user);
    state = user;
  }

  Future<void> updateUser({
    String? name,
    String? email,
    String? avatarUrl,
  }) async {
    final current = state;
    if (current == null) return;
    await setUser(
      current.copyWith(name: name, email: email, avatarUrl: avatarUrl),
    );
  }

  Future<void> clear() async {
    await _repository.deleteUser();
    state = null;
  }
}

final userStoreProvider = NotifierProvider<UserStore, User?>(UserStore.new);
