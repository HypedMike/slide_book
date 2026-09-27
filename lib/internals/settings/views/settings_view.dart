import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/providers/ai_provider.dart';
import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';

const _providerLabels = {
  AiProviderKind.openAi: 'OpenAI GPT-4o',
  AiProviderKind.anthropic: 'Anthropic Claude',
  AiProviderKind.gemini: 'Google Gemini',
};

/// Provider, generation and appearance preferences — `isSettings` in the
/// design. There is no settings repository yet, so fields are local-only,
/// same as the mock (its "Save changes" button has no handler either).
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  AiProviderKind _provider = AiProviderKind.anthropic;
  String _language = 'English';
  String _questionCount = '6';
  bool _apiKeyVisible = false;

  @override
  Widget build(BuildContext context) {
    final colors = ref.watch(appColorsProvider);
    final themeMode = ref.watch(themeModeStoreProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: dsText(weight: FontWeight.w700, size: 24, height: 1.3, color: colors.labelStrong),
            ),
            const SizedBox(height: 24),
            _SectionLabel('AI'),
            const SizedBox(height: 12),
            DSSelect(
              label: 'Provider',
              value: _providerLabels[_provider]!,
              options: AiProviderKind.values.map((k) => _providerLabels[k]!).toList(),
              onChanged: (label) => setState(
                () => _provider = _providerLabels.entries
                    .firstWhere((e) => e.value == label)
                    .key,
              ),
            ),
            const SizedBox(height: 14),
            DSTextField(
              label: 'API key',
              hint: 'sk-••••••••••••',
              obscure: !_apiKeyVisible,
              trailing: TextButton(
                onPressed: () => setState(() => _apiKeyVisible = !_apiKeyVisible),
                child: Text(_apiKeyVisible ? 'Hide' : 'Show'),
              ),
            ),
            const SizedBox(height: 24),
            const DSDivider(),
            const SizedBox(height: 20),
            _SectionLabel('Generation'),
            const SizedBox(height: 12),
            DSSelect(
              label: 'Output language',
              value: _language,
              options: const ['English', 'Korean', 'Spanish'],
              onChanged: (v) => setState(() => _language = v),
            ),
            const SizedBox(height: 14),
            DSSelect(
              label: 'Questions per lesson',
              value: _questionCount,
              options: const ['4', '6', '8', '10'],
              onChanged: (v) => setState(() => _questionCount = v),
            ),
            const SizedBox(height: 24),
            const DSDivider(),
            const SizedBox(height: 20),
            _SectionLabel('Appearance'),
            const SizedBox(height: 12),
            SizedBox(
              width: 260,
              child: DSSegmentedControl<ThemeMode>(
                items: const [(ThemeMode.light, 'Light'), (ThemeMode.dark, 'Dark')],
                value: themeMode,
                onChanged: (_) => ref.read(themeModeStoreProvider.notifier).toggle(),
              ),
            ),
            const SizedBox(height: 28),
            const Align(
              alignment: Alignment.centerRight,
              child: DSButton(label: 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends ConsumerWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    return Text(
      text,
      style: dsText(weight: FontWeight.w600, size: 15, height: 1.3, color: colors.labelStrong),
    );
  }
}
