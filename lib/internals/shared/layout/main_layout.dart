import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/internals/shared/components/sidebar/sidebar.dart';
import 'package:slide_book/internals/shared/components/top_bar.dart';
import 'package:slide_book/internals/shared/theme/theme_mode_store.dart';

/// Shared page shell: an optional [sidebar] on the left, and an optional
/// [topBar] above the [child]. Both default to the app's standard ones and
/// can be replaced, or removed with [showSidebar] / [showTopBar].
class MainLayout extends ConsumerWidget {
  const MainLayout({
    super.key,
    required this.child,
    this.sidebar = const Sidebar(),
    this.topBar = const TopBar(),
    this.showSidebar = true,
    this.showTopBar = true,
  });

  final Widget child;
  final Widget sidebar;
  final Widget topBar;
  final bool showSidebar;
  final bool showTopBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);

    return Scaffold(
      backgroundColor: colors.bgNormal,
      body: SafeArea(
        child: Row(
          children: [
            if (showSidebar) sidebar,
            Expanded(
              child: Column(
                children: [
                  if (showTopBar) topBar,
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
