import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/firebase_options.dart';
import 'package:slide_book/router.dart';

import 'internals/auth/repositories/auth_repository.dart';
import 'internals/sync/services/lesson_sync_service.dart';

import 'internals/course/repositories/course_repository.dart';
import 'internals/course/repositories/lesson_repository.dart';
import 'internals/course/storage/indexed_db_resource_file_storage.dart';
import 'internals/course/storage/resource_file_storage.dart';
import 'internals/course/stores/resources_directory_store.dart';
import 'internals/database/app_database.dart';
import 'internals/database/indexed_db_database.dart';
import 'internals/database/sqlite_database.dart';
import 'internals/shared/theme/app_colors.dart';
import 'internals/shared/theme/theme_mode_store.dart';
import 'internals/storage/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorage = await LocalStorage.create();

  // Firebase powers optional login + cloud sync. Without keys (see
  // DefaultFirebaseOptions) the app just runs fully offline.
  var firebaseAvailable = false;
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseAvailable = true;
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
    }
  }

  // SQLite has no web backend, so the browser build persists through
  // IndexedDB instead; every other platform uses real SQLite on disk.
  //
  // `version` must be bumped whenever a store/table is added, or existing
  // installs (already at the old version) never run the create step for it.
  final AppDatabase database = kIsWeb
      ? await IndexedDbDatabase.open(
          'slide_book',
          storeNames: [CourseRepository.table, LessonRepository.table],
          version: 2,
        )
      : await SqliteDatabase.open(
          version: 2,
          onCreate: (db, version) async {
            await CourseRepository.createSchema(db, version);
            await LessonRepository.createSchema(db, version);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await CourseRepository.createSchema(db, newVersion);
            await LessonRepository.createSchema(db, newVersion);
          },
        );
  final courseRepository = CourseRepository(database);
  final lessonRepository = LessonRepository(database);
  await courseRepository.load();
  await lessonRepository.load();

  // Web has no filesystem to save resource files to, so it stores their
  // bytes in IndexedDB instead; every other platform saves them to a
  // user-chosen folder on disk (see `resourceFileStorageProvider`).
  final ResourceFileStorage? webResourceFileStorage = kIsWeb
      ? await IndexedDbResourceFileStorage.open()
      : null;

  runApp(
    ProviderScope(
      overrides: [
        localStorageProvider.overrideWithValue(localStorage),
        firebaseAvailableProvider.overrideWithValue(firebaseAvailable),
        appDatabaseProvider.overrideWithValue(database),
        courseRepositoryProvider.overrideWithValue(courseRepository),
        lessonRepositoryProvider.overrideWithValue(lessonRepository),
        if (webResourceFileStorage != null)
          resourceFileStorageProvider.overrideWithValue(
            webResourceFileStorage,
          ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeStoreProvider);
    ref.watch(lessonSyncProvider);
    return MaterialApp(
      title: 'Anchor',
      themeMode: themeMode,
      theme: _buildTheme(AppColors.light, Brightness.light),
      darkTheme: _buildTheme(AppColors.dark, Brightness.dark),
      routes: router,
    );
  }

  ThemeData _buildTheme(AppColors colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: colors.bgNormal,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primaryNormal,
        brightness: brightness,
        surface: colors.bgNormal,
      ),
    );
  }
}
