import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/providers/ai_provider.dart';
import '../../ai/providers/anthropic_provider.dart';
import '../../ai/providers/claude_code_provider.dart';
import '../../ai/providers/gemini_provider.dart';
import '../../ai/providers/openai_provider.dart';
import '../../shared/components/ds_buttons.dart';
import '../../shared/components/ds_inputs.dart';
import '../../shared/components/ds_misc.dart';
import '../../shared/components/ds_section_label.dart';
import '../../shared/theme/app_tokens.dart';
import '../../shared/theme/theme_mode_store.dart';
import '../components/claude_code_status_row.dart';
import '../models/app_settings.dart';
import '../stores/settings_store.dart';

const _providerLabels = {
  AiProviderKind.openAi: 'OpenAI GPT-4o',
  AiProviderKind.anthropic: 'Anthropic Claude',
  AiProviderKind.gemini: 'Google Gemini',
  AiProviderKind.claudeCode: 'Claude Code (CLI)',
};

String _defaultModelHint(AiProviderKind kind) => switch (kind) {
  AiProviderKind.openAi => OpenAiProvider.defaultModel,
  AiProviderKind.anthropic => AnthropicProvider.defaultModel,
  AiProviderKind.gemini => GeminiProvider.defaultModel,
  AiProviderKind.claudeCode => 'CLI default',
};

/// Provider, generation and appearance preferences — `isSettings` in the
/// design. AI and generation fields are edited locally and persisted to
/// [settingsStoreProvider] by "Save changes"; the theme applies immediately.
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  late AiProviderKind _provider;
  late String _language;
  late final TextEditingController _apiKey;
  late final TextEditingController _model;
  late final Map<AiProviderKind, String> _models;
  bool _apiKeyVisible = false;
  ClaudeCodeStatus? _claudeCodeStatus;

  void _selectProvider(AiProviderKind provider) {
    _models[_provider] = _model.text;
    _model.text = _models[provider] ?? '';
    setState(() => _provider = provider);
    if (provider == AiProviderKind.claudeCode) _checkClaudeCode();
  }

  Future<void> _checkClaudeCode() async {
    setState(() => _claudeCodeStatus = ClaudeCodeStatus.checking);
    final installed = await ClaudeCodeProvider.isInstalled();
    if (!mounted) return;
    setState(
      () => _claudeCodeStatus = installed
          ? ClaudeCodeStatus.available
          : ClaudeCodeStatus.notFound,
    );
  }

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsStoreProvider);
    _provider = settings.provider;
    _language = settings.outputLanguage;
    _apiKey = TextEditingController(text: settings.apiKey);
    _models = {...settings.models};
    _model = TextEditingController(text: _models[_provider] ?? '');
    if (_provider == AiProviderKind.claudeCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkClaudeCode());
    }
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    _models[_provider] = _model.text.trim();
    await ref.read(settingsStoreProvider.notifier).save(
      AppSettings(
        provider: _provider,
        apiKey: _apiKey.text.trim(),
        outputLanguage: _language,
        models: _models,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Settings saved')));
    }
  }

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
            DSSectionLabel('AI'),
            const SizedBox(height: 12),
            DSSelect(
              label: 'Provider',
              value: _providerLabels[_provider]!,
              options: AiProviderKind.values.map((k) => _providerLabels[k]!).toList(),
              onChanged: (label) => _selectProvider(
                _providerLabels.entries.firstWhere((e) => e.value == label).key,
              ),
            ),
            const SizedBox(height: 14),
            if (_provider == AiProviderKind.claudeCode)
              ClaudeCodeStatusRow(status: _claudeCodeStatus ?? ClaudeCodeStatus.checking)
            else
              DSTextField(
                label: 'API key',
                hint: 'sk-••••••••••••',
                controller: _apiKey,
                obscure: !_apiKeyVisible,
                trailing: TextButton(
                  onPressed: () => setState(() => _apiKeyVisible = !_apiKeyVisible),
                  child: Text(_apiKeyVisible ? 'Hide' : 'Show'),
                ),
              ),
            const SizedBox(height: 14),
            DSTextField(
              label: 'Model',
              hint: _defaultModelHint(_provider),
              controller: _model,
            ),
            const SizedBox(height: 24),
            const DSDivider(),
            const SizedBox(height: 20),
            DSSectionLabel('Generation'),
            const SizedBox(height: 12),
            DSSelect(
              label: 'Output language',
              value: _language,
              options: outputLanguages,
              onChanged: (v) => setState(() => _language = v),
            ),
            const SizedBox(height: 24),
            const DSDivider(),
            const SizedBox(height: 20),
            DSSectionLabel('Appearance'),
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
            Align(
              alignment: Alignment.centerRight,
              child: DSButton(label: 'Save changes', onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
