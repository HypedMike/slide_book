import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/router.dart';

import 'internals/shared/theme/app_colors.dart';
import 'internals/shared/theme/theme_mode_store.dart';
import 'internals/storage/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorage = await LocalStorage.create();

  runApp(
    ProviderScope(
      overrides: [localStorageProvider.overrideWithValue(localStorage)],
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
