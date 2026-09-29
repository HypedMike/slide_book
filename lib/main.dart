import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/router.dart';

import 'internals/course/repositories/course_repository.dart';
import 'internals/database/app_database.dart';
import 'internals/database/indexed_db_database.dart';
import 'internals/database/sqlite_database.dart';
import 'internals/shared/theme/app_colors.dart';
import 'internals/shared/theme/theme_mode_store.dart';
import 'internals/storage/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorage = await LocalStorage.create();

  // SQLite has no web backend, so the browser build persists through
  // IndexedDB instead; every other platform uses real SQLite on disk.
  final AppDatabase database = kIsWeb
      ? await IndexedDbDatabase.open(
          'slide_book',
          storeNames: [CourseRepository.table],
        )
      : await SqliteDatabase.open(
          version: 1,
          onCreate: CourseRepository.createSchema,
        );
  final courseRepository = CourseRepository(database);
  await courseRepository.load();

  runApp(
    ProviderScope(
      overrides: [
        localStorageProvider.overrideWithValue(localStorage),
        appDatabaseProvider.overrideWithValue(database),
        courseRepositoryProvider.overrideWithValue(courseRepository),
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
