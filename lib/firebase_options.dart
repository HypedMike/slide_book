import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration, read from `--dart-define`s so no keys are
/// committed. Pass them to `flutter run` / `flutter build`:
///
///     --dart-define=FIREBASE_API_KEY=...
///     --dart-define=FIREBASE_APP_ID=...
///     --dart-define=FIREBASE_MESSAGING_SENDER_ID=...
///     --dart-define=FIREBASE_AUTH_DOMAIN=slidebook-9328f.firebaseapp.com
///
/// Take the values from Firebase console → Project settings → Your apps.
/// `FIREBASE_APP_ID` is per platform (web/Android/iOS/macOS), so use the
/// one of the platform being built. Without an API key and app id the app
/// still runs, just without login or cloud sync (see [isConfigured]).
/// Running `flutterfire configure` and replacing this file works too.
class DefaultFirebaseOptions {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'slidebook-9328f',
  );
  static const _authDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    defaultValue: 'slidebook-9328f.firebaseapp.com',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'slidebook-9328f.firebasestorage.app',
  );

  static bool get isConfigured => _apiKey.isNotEmpty && _appId.isNotEmpty;

  static FirebaseOptions get currentPlatform => const FirebaseOptions(
    apiKey: _apiKey,
    appId: _appId,
    messagingSenderId: _senderId,
    projectId: _projectId,
    authDomain: _authDomain,
    storageBucket: _storageBucket,
  );
}
