enum NotificationCategory {
  dailyReminder,
  savedUpdate,
  pendingDocuments,
  verifiedDeadline,
}

class AppNotificationItem {
  final String id;
  final String title;
  final String detail;
  final NotificationCategory category;
  final DateTime timestamp;
  final bool read;
  final String? schemeId;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.category,
    required this.timestamp,
    this.read = false,
    this.schemeId,
  });

  AppNotificationItem copyWith({bool? read}) {
    return AppNotificationItem(
      id: id,
      title: title,
      detail: detail,
      category: category,
      timestamp: timestamp,
      read: read ?? this.read,
      schemeId: schemeId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'detail': detail,
        'category': category.name,
        'timestamp': timestamp.toIso8601String(),
        'read': read,
        'schemeId': schemeId,
      };

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String? ?? 'dailyReminder';
    final cat = NotificationCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => NotificationCategory.dailyReminder,
    );
    return AppNotificationItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      category: cat,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      read: json['read'] == true,
      schemeId: json['schemeId'] as String?,
    );
  }
}

class NotificationSettings {
  final bool enabled;
  final bool permissionGranted;
  final bool dailyReminders;
  final int reminderHour;
  final int reminderMinute;
  final bool savedSchemeUpdates;
  final bool pendingDocumentsAlerts;
  final bool verifiedDeadlinesAlerts;

  const NotificationSettings({
    this.enabled = true,
    this.permissionGranted = false,
    this.dailyReminders = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.savedSchemeUpdates = true,
    this.pendingDocumentsAlerts = true,
    this.verifiedDeadlinesAlerts = true,
  });

  NotificationSettings copyWith({
    bool? enabled,
    bool? permissionGranted,
    bool? dailyReminders,
    int? reminderHour,
    int? reminderMinute,
    bool? savedSchemeUpdates,
    bool? pendingDocumentsAlerts,
    bool? verifiedDeadlinesAlerts,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      permissionGranted: permissionGranted ?? this.permissionGranted,
      dailyReminders: dailyReminders ?? this.dailyReminders,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      savedSchemeUpdates: savedSchemeUpdates ?? this.savedSchemeUpdates,
      pendingDocumentsAlerts:
          pendingDocumentsAlerts ?? this.pendingDocumentsAlerts,
      verifiedDeadlinesAlerts:
          verifiedDeadlinesAlerts ?? this.verifiedDeadlinesAlerts,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'permissionGranted': permissionGranted,
        'dailyReminders': dailyReminders,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'savedSchemeUpdates': savedSchemeUpdates,
        'pendingDocumentsAlerts': pendingDocumentsAlerts,
        'verifiedDeadlinesAlerts': verifiedDeadlinesAlerts,
      };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] != false,
      permissionGranted: json['permissionGranted'] == true,
      dailyReminders: json['dailyReminders'] != false,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 9,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      savedSchemeUpdates: json['savedSchemeUpdates'] != false,
      pendingDocumentsAlerts: json['pendingDocumentsAlerts'] != false,
      verifiedDeadlinesAlerts: json['verifiedDeadlinesAlerts'] != false,
    );
  }
}
