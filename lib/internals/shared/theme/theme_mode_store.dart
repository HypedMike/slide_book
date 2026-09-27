import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_colors.dart';

/// Light/dark toggle — mirrors the design's `theme` state + `toggleTheme`.
class ThemeModeStore extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void toggle() =>
      state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

final themeModeStoreProvider = NotifierProvider<ThemeModeStore, ThemeMode>(
  ThemeModeStore.new,
);

/// The semantic color set for the currently active theme mode.
final appColorsProvider = Provider<AppColors>((ref) {
  final mode = ref.watch(themeModeStoreProvider);
  return mode == ThemeMode.dark ? AppColors.dark : AppColors.light;
});
