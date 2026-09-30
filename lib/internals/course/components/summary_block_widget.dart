import 'package:flutter/material.dart';

import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_colors.dart';
import '../../shared/theme/app_tokens.dart';
import '../models/summary_block.dart';

/// Renders a single [SummaryBlock] according to its kind.
class SummaryBlockWidget extends StatelessWidget {
  const SummaryBlockWidget({super.key, required this.block, required this.colors});

  final SummaryBlock block;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      SummaryHeading(:final text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(
            text,
            style: dsText(weight: FontWeight.w600, size: 15, height: 1.4, color: colors.labelStrong),
          ),
        ),
      SummaryParagraph(:final text) => Text(
          text,
          style: dsText(weight: FontWeight.w500, size: 14, height: 1.65, color: colors.labelNormal),
        ),
      SummaryTerms(:final terms) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final t in terms) ContentBadge(label: t, accentColor: colors.accentViolet)],
        ),
      SummaryBullets(:final items) => Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: dsText(weight: FontWeight.w500, size: 14, color: colors.labelNormal)),
                      Expanded(
                        child: Text(
                          item,
                          style: dsText(weight: FontWeight.w500, size: 14, height: 1.6, color: colors.labelNormal),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    };
  }
}
