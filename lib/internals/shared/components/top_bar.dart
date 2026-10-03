import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../router.dart';
import '../theme/theme_mode_store.dart';
import 'ds_buttons.dart';
import 'ds_inputs.dart';
import 'ds_misc.dart';

class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final isDark = ref.watch(themeModeStoreProvider) == ThemeMode.dark;

    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.lineNeutral)),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 360,
              child: DSTextField(
                hint: 'Search courses & lessons  (Ctrl+K)',
                leadingIcon: Icons.search,
              ),
            ),
            const Spacer(),
            DSIconButton(
              icon: isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onPressed: () =>
                  ref.read(themeModeStoreProvider.notifier).toggle(),
            ),
            const SizedBox(width: 4),
            DSIconButton(
              icon: Icons.settings_outlined,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.settings),
            ),
            const SizedBox(width: 8),
            const DSAvatar(size: 32),
          ],
        ),
      ),
    );
  }
}
