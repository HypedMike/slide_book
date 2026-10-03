import 'package:flutter/widgets.dart';
import 'package:slide_book/internals/course/views/home_view.dart';
import 'package:slide_book/internals/settings/views/settings_view.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const settings = '/settings';
}

Map<String, WidgetBuilder> router = {
  AppRoutes.home: (context) => const HomeView(),
  AppRoutes.settings: (context) => const SettingsView(),
};
