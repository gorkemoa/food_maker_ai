import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/localization_service.dart';
import '../services/theme_service.dart';
import '../services/constants.dart';
import '../viewmodels/settings_viewmodel.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsViewModel>();
    _apiKeyController = TextEditingController(text: settings.apiKey);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveApiKey() async {
    final settings = context.read<SettingsViewModel>();
    await settings.saveApiKey(_apiKeyController.text);
    if (!mounted) return;
    final loc = context.read<LocalizationService>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc('settings_api_key_saved')),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, LocalizationService loc,
      SettingsViewModel settings) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => _LanguagePicker(
        currentCode: settings.languageCode,
        onSelect: (code) async {
          await settings.setLanguage(code);
          if (!context.mounted) return;
          context.read<LocalizationService>().setLanguage(code);
        },
      ),
    );
  }

  void _showThemePicker(BuildContext context, LocalizationService loc,
      SettingsViewModel settings) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => _ThemePicker(
        current: settings.themeMode,
        loc: loc,
        onSelect: (mode) => settings.setThemeMode(mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationService>();
    final settings = context.watch<SettingsViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final surface = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final surface2 = isDark ? AppTheme.darkSurface2 : AppTheme.lightSurface2;
    final outline = isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textSecondary =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;

    // Get current language info
    final currentLang = AppConstants.supportedLanguages
        .firstWhere((l) => l['code'] == settings.languageCode,
            orElse: () => AppConstants.supportedLanguages[0]);

    // Theme mode label
    String themeModeLabel;
    switch (settings.themeMode) {
      case ThemeMode.light:
        themeModeLabel = loc('theme_light');
        break;
      case ThemeMode.dark:
        themeModeLabel = loc('theme_dark');
        break;
      case ThemeMode.system:
        themeModeLabel = loc('theme_system');
        break;
    }

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Text(
                loc('settings_title'),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -1.0,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).padding.bottom + 32,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ─── API Key ────────────────────────────────────────────────
                _GroupLabel(label: loc('settings_api_key'), textColor: textSecondary),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _apiKeyController,
                              obscureText: _obscureKey,
                              style: TextStyle(color: textPrimary, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: loc('settings_api_key_hint'),
                                hintStyle: TextStyle(
                                    color: textSecondary, fontSize: 14),
                                filled: true,
                                fillColor: surface2,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: outline),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: outline),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: AppTheme.primaryGold, width: 1.5),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 12),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                      () => _obscureKey = !_obscureKey),
                                  icon: Icon(
                                    _obscureKey
                                        ? CupertinoIcons.eye
                                        : CupertinoIcons.eye_slash,
                                    size: 18,
                                    color: textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _saveApiKey,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                loc('settings_api_key_save'),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 13, color: textSecondary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              loc('settings_api_key_info'),
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // ─── Language ────────────────────────────────────────────────
                _GroupLabel(
                    label: loc('settings_language'),
                    textColor: textSecondary),
                const SizedBox(height: 8),
                _SettingRow(
                  icon: '🌍',
                  title: loc('settings_language'),
                  value:
                      '${currentLang['flag']} ${currentLang['name']}',
                  surface: surface,
                  outline: outline,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onTap: () =>
                      _showLanguagePicker(context, loc, settings),
                ).animate(delay: 150.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // ─── Appearance ──────────────────────────────────────────────
                _GroupLabel(
                    label: loc('settings_theme'),
                    textColor: textSecondary),
                const SizedBox(height: 8),
                _SettingRow(
                  icon: isDark ? '🌙' : '☀️',
                  title: loc('settings_theme'),
                  value: themeModeLabel,
                  surface: surface,
                  outline: outline,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  onTap: () =>
                      _showThemePicker(context, loc, settings),
                ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 28),

                // ─── About ───────────────────────────────────────────────────
                _GroupLabel(
                    label: loc('settings_about'),
                    textColor: textSecondary),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.primaryGold,
                              Color(0xFFFF8C00),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('✨', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${loc('settings_version')} ${AppConstants.appVersion}',
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate(delay: 250.ms).fadeIn(duration: 400.ms).slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String label;
  final Color textColor;

  const _GroupLabel({required this.label, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final Color surface;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.surface,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: outline),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: textSecondary),
          ],
        ),
      ),
    );
  }
}

// ─── Language Picker ──────────────────────────────────────────────────────────
class _LanguagePicker extends StatelessWidget {
  final String currentCode;
  final ValueChanged<String> onSelect;

  const _LanguagePicker(
      {required this.currentCode, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;

    return CupertinoActionSheet(
      actions: AppConstants.supportedLanguages.map((lang) {
        final isSelected = lang['code'] == currentCode;
        return CupertinoActionSheetAction(
          onPressed: () {
            onSelect(lang['code']!);
            Navigator.of(context).pop();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(
                lang['name']!,
                style: TextStyle(
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? AppTheme.primaryGold
                      : textPrimary,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check_rounded,
                    size: 16, color: AppTheme.primaryGold),
              ],
            ],
          ),
        );
      }).toList(),
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
    );
  }
}

// ─── Theme Picker ─────────────────────────────────────────────────────────────
class _ThemePicker extends StatelessWidget {
  final ThemeMode current;
  final LocalizationService loc;
  final ValueChanged<ThemeMode> onSelect;

  const _ThemePicker(
      {required this.current, required this.loc, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final options = [
      (ThemeMode.system, '⚙️', loc('theme_system')),
      (ThemeMode.light, '☀️', loc('theme_light')),
      (ThemeMode.dark, '🌙', loc('theme_dark')),
    ];

    return CupertinoActionSheet(
      actions: options.map((opt) {
        final (mode, emoji, label) = opt;
        final isSelected = mode == current;
        return CupertinoActionSheetAction(
          onPressed: () {
            onSelect(mode);
            Navigator.of(context).pop();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected
                      ? AppTheme.primaryGold
                      : textPrimary,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check_rounded,
                    size: 16, color: AppTheme.primaryGold),
              ],
            ],
          ),
        );
      }).toList(),
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
    );
  }
}
