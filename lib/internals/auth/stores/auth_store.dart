import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../user/models/user.dart';
import '../repositories/auth_repository.dart';

/// The Firebase-authenticated user; `null` while signed out (or when
/// Firebase isn't available).
final authUserProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).userChanges(),
);
