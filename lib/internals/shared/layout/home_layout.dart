import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:slide_book/internals/shared/components/sidebar/sidebar.dart';
import 'package:slide_book/internals/shared/components/top_bar.dart';
import 'package:slide_book/internals/shared/theme/theme_mode_store.dart';

class HomeLayout extends ConsumerWidget {
  const HomeLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);

    return Scaffold(
      backgroundColor: colors.bgNormal,
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Column(
              children: [
                const TopBar(),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
