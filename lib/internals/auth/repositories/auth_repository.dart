import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../user/models/user.dart';

/// Whether Firebase was initialized at startup. Overridden in `main.dart`;
/// `false` when the app was built without Firebase keys, in which case
/// login and cloud sync are simply unavailable.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

/// Email/password login through Firebase Auth.
class AuthRepository {
  AuthRepository(this._auth);

  final fb.FirebaseAuth? _auth;

  bool get isAvailable => _auth != null;

  /// Emits the signed-in [User], or `null` when signed out.
  Stream<User?> userChanges() {
    final auth = _auth;
    if (auth == null) return Stream.value(null);
    return auth.userChanges().map(_toUser);
  }

  Future<void> signIn(String email, String password) async {
    await _auth!.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    await _auth!.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Opens Google's sign-in (a popup on web, the platform's own flow
  /// elsewhere) and signs into Firebase with the result.
  Future<void> signInWithGoogle() async {
    final provider = fb.GoogleAuthProvider();
    if (kIsWeb) {
      await _auth!.signInWithPopup(provider);
    } else {
      await _auth!.signInWithProvider(provider);
    }
  }

  /// Whether [error] is just the user closing the Google sign-in window.
  static bool isCancellation(Object error) =>
      error is fb.FirebaseAuthException &&
      const {
        'popup-closed-by-user',
        'cancelled-popup-request',
        'canceled',
        'web-context-canceled',
      }.contains(error.code);

  Future<void> signOut() => _auth!.signOut();

  static User? _toUser(fb.User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    return User(
      id: user.uid,
      name: user.displayName ?? email,
      email: email,
      avatarUrl: user.photoURL,
    );
  }

  /// A short, user-facing explanation of why [error] happened.
  static String describeError(Object error) {
    if (error is fb.FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'That email address isn’t valid.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Wrong email or password.',
        'email-already-in-use' => 'An account with this email already exists.',
        'weak-password' => 'The password is too weak (min. 6 characters).',
        'too-many-requests' => 'Too many attempts. Try again later.',
        'network-request-failed' => 'Network error. Check your connection.',
        _ => error.message ?? 'Authentication failed (${error.code}).',
      };
    }
    return error.toString();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(firebaseAvailableProvider) ? fb.FirebaseAuth.instance : null,
  ),
);
