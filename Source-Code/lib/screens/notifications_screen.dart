import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/notification_models.dart';
import '../state/savevia_store.dart';

class NotificationsScreen extends StatelessWidget {
  final SaveviaStore store;

  const NotificationsScreen({
    super.key,
    required this.store,
  });

  IconData _iconForCategory(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.dailyReminder:
        return Icons.alarm_rounded;
      case NotificationCategory.savedUpdate:
        return Icons.bookmark_added_rounded;
      case NotificationCategory.pendingDocuments:
        return Icons.description_rounded;
      case NotificationCategory.verifiedDeadline:
        return Icons.event_available_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final strings = AppStrings(store.languageCode);
        final settings = store.notificationSettings;
        final history = store.notifications;
        final theme = Theme.of(context);
        final timeLabel =
            '${settings.reminderHour.toString().padLeft(2, '0')}:${settings.reminderMinute.toString().padLeft(2, '0')}';

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.text('notificationsTitle')),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Permission & Master Switch Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppGradients.heroBanner,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppPalette.crispWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.notifications_active_rounded,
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
                                strings.text('notificationPermission'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppPalette.crispWhite,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                settings.permissionGranted
                                    ? strings.text('permissionGranted')
                                    : strings.text('permissionRequired'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppPalette.crispWhite.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!settings.permissionGranted)
                          FilledButton(
                            onPressed: store.requestNotificationPermission,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppPalette.crispWhite,
                              foregroundColor: AppPalette.deepBlue,
                            ),
                            child: Text(strings.text('grantPermission')),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      strings.text('backgroundSupportNote'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppPalette.crispWhite.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Master Enable/Disable + Reminder Settings
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      title: Text(
                        strings.text('enableNotifications'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        settings.enabled
                            ? strings.text('permissionGranted')
                            : strings.text('permissionRequired'),
                      ),
                      value: settings.enabled,
                      onChanged: store.setNotificationsEnabled,
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        strings.text('reminderSettings'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppPalette.primaryBlue,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      title: Text(strings.text('dailyReminders')),
                      subtitle: Text('${strings.text('reminderTime')}: $timeLabel'),
                      value: settings.dailyReminders,
                      onChanged: settings.enabled
                          ? (val) => store.updateNotificationSettings(
                                dailyReminders: val,
                              )
                          : null,
                    ),
                    ListTile(
                      enabled: settings.enabled && settings.dailyReminders,
                      leading: const Icon(
                        Icons.schedule_rounded,
                        color: AppPalette.primaryBlue,
                      ),
                      title: Text(strings.text('reminderTime')),
                      trailing: Chip(label: Text(timeLabel)),
                      onTap: settings.enabled && settings.dailyReminders
                          ? () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(
                                  hour: settings.reminderHour,
                                  minute: settings.reminderMinute,
                                ),
                              );
                              if (picked != null) {
                                await store.updateNotificationSettings(
                                  reminderHour: picked.hour,
                                  reminderMinute: picked.minute,
                                );
                              }
                            }
                          : null,
                    ),
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      title: Text(strings.text('savedSchemeUpdates')),
                      value: settings.savedSchemeUpdates,
                      onChanged: settings.enabled
                          ? (val) => store.updateNotificationSettings(
                                savedSchemeUpdates: val,
                              )
                          : null,
                    ),
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      title: Text(strings.text('pendingDocsAlerts')),
                      value: settings.pendingDocumentsAlerts,
                      onChanged: settings.enabled
                          ? (val) => store.updateNotificationSettings(
                                pendingDocumentsAlerts: val,
                              )
                          : null,
                    ),
                    SwitchListTile(
                      activeThumbColor: AppPalette.civicGreen,
                      title: Text(strings.text('verifiedDeadlines')),
                      value: settings.verifiedDeadlinesAlerts,
                      onChanged: settings.enabled
                          ? (val) => store.updateNotificationSettings(
                                verifiedDeadlinesAlerts: val,
                              )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: settings.enabled
                              ? store.syncAutomaticReminders
                              : null,
                          icon: const Icon(Icons.sync_rounded),
                          label: Text(strings.text('syncRemindersNow')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notification History
              Row(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: AppPalette.primaryBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${strings.text('notificationHistory')} (${history.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (store.unreadNotificationCount > 0)
                    TextButton(
                      onPressed: store.markAllNotificationsRead,
                      child: Text(strings.text('markAllRead')),
                    ),
                  if (history.isNotEmpty)
                    TextButton(
                      onPressed: store.clearNotificationHistory,
                      child: Text(strings.text('clearHistory')),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (history.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(strings.text('noNotifications')),
                  ),
                )
              else
                for (final n in history)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: n.read
                            ? theme.colorScheme.outlineVariant.withValues(alpha: 0.6)
                            : AppPalette.civicGreen,
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            n.read ? AppPalette.skyTint : AppPalette.mintTint,
                        child: Icon(
                          _iconForCategory(n.category),
                          size: 19,
                          color: n.read
                              ? AppPalette.primaryBlue
                              : AppPalette.civicGreen,
                        ),
                      ),
                      title: Text(
                        n.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${n.detail}\n${n.timestamp.hour.toString().padLeft(2, '0')}:${n.timestamp.minute.toString().padLeft(2, '0')}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
