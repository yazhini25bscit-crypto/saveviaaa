import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../state/savevia_store.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  final SaveviaStore store;

  const SettingsScreen({
    super.key,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final strings = AppStrings(store.languageCode);
        final theme = Theme.of(context);
        final isDark = store.themeMode == ThemeMode.dark;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.text('settingsTitle')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppGradients.heroBanner,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppPalette.crispWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.settings_rounded,
                        color: AppPalette.crispWhite,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('settingsTitle'),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppPalette.crispWhite,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            strings.text('languageSubtitle'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppPalette.crispWhite.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Language Selection Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.translate_rounded,
                            color: AppPalette.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.text('languageSettings'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      RadioGroup<String>(
                        groupValue: store.languageCode,
                        onChanged: (val) {
                          if (val == null) return;
                          store.setLanguage(val);
                          final nextStrings = AppStrings(val);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${nextStrings.text('languageSavedMsg')}: ${AppStrings.languageNames[val]}',
                              ),
                            ),
                          );
                        },
                        child: Column(
                          children: AppStrings.languageNames.entries
                              .map(
                                (entry) => RadioListTile<String>(
                                  value: entry.key,
                                  activeColor: AppPalette.civicGreen,
                                  title: Text(
                                    entry.value,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Appearance & Notifications Shortcuts
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: AppPalette.primaryBlue,
                      ),
                      title: Text(strings.text('appearanceSettings')),
                      subtitle: Text(
                        isDark
                            ? strings.text('darkModeLabel')
                            : strings.text('lightModeLabel'),
                      ),
                      value: isDark,
                      onChanged: (_) => store.toggleThemeMode(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_active_rounded,
                        color: AppPalette.civicGreen,
                      ),
                      title: Text(strings.text('notificationsTitle')),
                      subtitle: Text(strings.text('reminderSettings')),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          buildSmoothRoute(
                            NotificationsScreen(store: store),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
