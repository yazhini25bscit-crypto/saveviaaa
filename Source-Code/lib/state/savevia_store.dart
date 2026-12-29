import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../data/schemes_seed.dart';
import '../l10n/app_strings.dart';
import '../models/notification_models.dart';
import '../models/scheme.dart';
import 'notification_service.dart';
import 'savevia_storage.dart';

class SaveviaStore extends ChangeNotifier {
  final SaveviaStorage? storage;
  final SaveviaNotificationBackend? notificationBackend;

  SaveviaStore({
    this.storage,
    this.notificationBackend,
  });

  String _languageCode = 'en';
  ThemeMode _themeMode = ThemeMode.system;
  String _searchQuery = '';
  SearchScope _searchScope = SearchScope.all;
  SchemeCategory? _selectedCategory;
  String? _selectedDepartment;
  bool _isSignedIn = false;
  bool _isGuest = false;
  String _userName = 'Citizen';
  String _userEmail = '';
  NotificationSettings _notificationSettings = const NotificationSettings();

  final List<GovernmentScheme> _schemes = List<GovernmentScheme>.from(seedSchemes);
  final Map<String, BookmarkRecord> _bookmarks = {
    'post-matric-scholarship': BookmarkRecord(
      schemeId: 'post-matric-scholarship',
      stage: BookmarkStage.preparing,
      note: 'Collect Tehsildar income certificate before November deadline.',
      updatedAt: DateTime(2026, 12, 29, 10, 30),
    ),
    'ayushman-health-cover': BookmarkRecord(
      schemeId: 'ayushman-health-cover',
      stage: BookmarkStage.saved,
      note: 'Check parents eligibility under 70+ Vaya Vandana senior cover.',
      updatedAt: DateTime(2026, 12, 29, 10, 15),
    ),
  };

  final Map<String, Map<String, bool>> _checklist = {
    'post-matric-scholarship': {
      'doc:pms-doc-aadhaar': true,
      'step:pms-step-1': true,
    },
  };

  final List<ActivityLogItem> _activity = [
    ActivityLogItem(
      id: 'act-seed-2',
      schemeId: 'post-matric-scholarship',
      message: 'Completed "Complete OTR & Bank DBT Check" for Post-Matric Scholarship.',
      timestamp: DateTime(2026, 12, 29, 10, 30),
    ),
    ActivityLogItem(
      id: 'act-seed-1',
      schemeId: 'ayushman-health-cover',
      message: 'Bookmarked Ayushman Bharat — PM-JAY Health Assurance.',
      timestamp: DateTime(2026, 12, 29, 10, 15),
    ),
  ];

  final List<String> _recentlyViewedIds = ['post-matric-scholarship'];

  final List<AppNotificationItem> _notifications = [
    AppNotificationItem(
      id: 'notif-1',
      title: 'Post-Matric Scholarship Window',
      detail: 'Verified deadline: Annual cycle Aug – Nov (Verified 29 Dec 2026).',
      category: NotificationCategory.verifiedDeadline,
      timestamp: DateTime(2026, 12, 29, 9, 0),
      read: false,
      schemeId: 'post-matric-scholarship',
    ),
    AppNotificationItem(
      id: 'notif-2',
      title: 'Pending Documents Reminder',
      detail: '3 documents pending across your bookmarked schemes.',
      category: NotificationCategory.pendingDocuments,
      timestamp: DateTime(2026, 12, 29, 9, 15),
      read: false,
      schemeId: 'post-matric-scholarship',
    ),
    AppNotificationItem(
      id: 'notif-3',
      title: 'PM-JAY 70+ Senior Health Cover',
      detail: 'Saved scheme update: Senior citizens aged 70+ can enroll via Aadhaar e-KYC.',
      category: NotificationCategory.savedUpdate,
      timestamp: DateTime(2026, 12, 28, 18, 0),
      read: true,
      schemeId: 'ayushman-health-cover',
    ),
  ];

  Future<void> loadFromStorage() async {
    await notificationBackend?.initialize();
    final activeStorage = storage;
    if (activeStorage == null) return;
    final raw = await activeStorage.readState();
    if (raw == null || raw.trim().isEmpty) {
      await activeStorage.writeState(serializeState());
      return;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final lang = decoded['languageCode'] as String?;
      if (lang != null && const ['en', 'ta', 'hi'].contains(lang)) {
        _languageCode = lang;
      }

      final themeName = decoded['themeMode'] as String?;
      if (themeName != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (m) => m.name == themeName,
          orElse: () => ThemeMode.system,
        );
      }

      final rawBookmarks = decoded['bookmarks'];
      if (rawBookmarks is Map<String, dynamic>) {
        _bookmarks.clear();
        for (final entry in rawBookmarks.entries) {
          if (entry.value is Map<String, dynamic>) {
            final record = BookmarkRecord.fromJson(entry.value as Map<String, dynamic>);
            if (record.schemeId.isNotEmpty) {
              _bookmarks[entry.key] = record;
            }
          }
        }
      }

      final rawChecklist = decoded['checklist'];
      if (rawChecklist is Map<String, dynamic>) {
        _checklist.clear();
        for (final entry in rawChecklist.entries) {
          if (entry.value is Map<String, dynamic>) {
            _checklist[entry.key] = (entry.value as Map<String, dynamic>).map(
              (k, v) => MapEntry(k, v == true),
            );
          }
        }
      }

      final rawActivity = decoded['activity'];
      if (rawActivity is List) {
        _activity
          ..clear()
          ..addAll(
            rawActivity
                .whereType<Map<String, dynamic>>()
                .map(ActivityLogItem.fromJson),
          );
      }

      final rawRecent = decoded['recentlyViewedIds'];
      if (rawRecent is List) {
        _recentlyViewedIds
          ..clear()
          ..addAll(rawRecent.whereType<String>());
      }

      final rawSettings = decoded['notificationSettings'];
      if (rawSettings is Map<String, dynamic>) {
        _notificationSettings = NotificationSettings.fromJson(rawSettings);
      }

      final rawNotifications = decoded['notifications'];
      if (rawNotifications is List) {
        _notifications
          ..clear()
          ..addAll(
            rawNotifications
                .whereType<Map<String, dynamic>>()
                .map(AppNotificationItem.fromJson),
          );
      }

      notifyListeners();
    } catch (_) {
      // Preserve defaults if persisted JSON is malformed
    }
  }

  String serializeState() {
    return jsonEncode({
      'version': 1,
      'languageCode': _languageCode,
      'themeMode': _themeMode.name,
      'bookmarks': _bookmarks.map((k, v) => MapEntry(k, v.toJson())),
      'checklist': _checklist,
      'activity': _activity.map((a) => a.toJson()).toList(),
      'recentlyViewedIds': _recentlyViewedIds,
      'notificationSettings': _notificationSettings.toJson(),
      'notifications': _notifications.map((n) => n.toJson()).toList(),
    });
  }

  void _persist() {
    final activeStorage = storage;
    if (activeStorage != null) {
      unawaited(activeStorage.writeState(serializeState()));
    }
  }

  String get languageCode => _languageCode;
  ThemeMode get themeMode => _themeMode;
  String get searchQuery => _searchQuery;
  SearchScope get searchScope => _searchScope;
  SchemeCategory? get selectedCategory => _selectedCategory;
  String? get selectedDepartment => _selectedDepartment;
  List<String> get departments =>
      _schemes.map((s) => s.ministry).toSet().toList()..sort();
  bool get isSignedIn => _isSignedIn;
  bool get isGuest => _isGuest;
  String get userName => _userName;
  String get userEmail => _userEmail;
  NotificationSettings get notificationSettings => _notificationSettings;
  List<GovernmentScheme> get schemes => List.unmodifiable(_schemes);
  List<GovernmentScheme> get popularSchemes =>
      _schemes.where((s) => s.isPopular).toList();
  List<GovernmentScheme> get savedSchemes =>
      _schemes.where((s) => _bookmarks.containsKey(s.id)).toList();
  List<ActivityLogItem> get activity => List.unmodifiable(_activity);
  int get bookmarkCount => _bookmarks.length;
  List<AppNotificationItem> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.read).length;

  int countForCategory(SchemeCategory category) =>
      _schemes.where((s) => s.category == category).length;

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].read) {
        _notifications[i] = _notifications[i].copyWith(read: true);
      }
    }
    _persist();
    notifyListeners();
  }

  void clearNotificationHistory() {
    _notifications.clear();
    _persist();
    notifyListeners();
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await (notificationBackend?.requestPermission() ??
        Future<bool>.value(true));
    _notificationSettings =
        _notificationSettings.copyWith(permissionGranted: granted);
    _persist();
    notifyListeners();
    if (granted && _notificationSettings.enabled) {
      await syncAutomaticReminders();
    }
    return granted;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationSettings = _notificationSettings.copyWith(enabled: enabled);
    if (!enabled) {
      await notificationBackend?.cancelAll();
    } else {
      await syncAutomaticReminders();
    }
    _persist();
    notifyListeners();
  }

  Future<void> updateNotificationSettings({
    bool? dailyReminders,
    int? reminderHour,
    int? reminderMinute,
    bool? savedSchemeUpdates,
    bool? pendingDocumentsAlerts,
    bool? verifiedDeadlinesAlerts,
  }) async {
    _notificationSettings = _notificationSettings.copyWith(
      dailyReminders: dailyReminders,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      savedSchemeUpdates: savedSchemeUpdates,
      pendingDocumentsAlerts: pendingDocumentsAlerts,
      verifiedDeadlinesAlerts: verifiedDeadlinesAlerts,
    );
    await syncAutomaticReminders();
    _persist();
    notifyListeners();
  }

  Future<void> syncAutomaticReminders() async {
    final s = _notificationSettings;
    if (!s.enabled) {
      await notificationBackend?.cancelAll();
      return;
    }
    final strings = AppStrings(_languageCode);

    if (s.dailyReminders) {
      final pendingCount = overallDocumentProgress.total - overallDocumentProgress.done;
      final body = savedSchemes.isEmpty
          ? strings.text('noRecentlyViewed')
          : '${savedSchemes.length} ${strings.text('savedSchemes')} • $pendingCount ${strings.text('pendingStatus')}';
      await notificationBackend?.scheduleDaily(
        id: 1001,
        hour: s.reminderHour,
        minute: s.reminderMinute,
        title: strings.text('dailyNotifTitle'),
        body: body,
      );
      _pushNotification(
        title: strings.text('dailyNotifScheduledTitle'),
        detail: '${strings.text('reminderTime')}: ${s.reminderHour.toString().padLeft(2, '0')}:${s.reminderMinute.toString().padLeft(2, '0')}',
        category: NotificationCategory.dailyReminder,
      );
    } else {
      await notificationBackend?.cancel(1001);
    }

    if (s.pendingDocumentsAlerts) {
      final docProg = overallDocumentProgress;
      final pendingDocs = docProg.total - docProg.done;
      if (pendingDocs > 0) {
        final target = savedSchemes.firstOrNull;
        await notificationBackend?.scheduleOneShot(
          id: 1002,
          scheduledAt: DateTime.now().add(const Duration(hours: 2)),
          title: strings.text('pendingDocsNotifTitle'),
          body: '$pendingDocs ${strings.text('pendingStatus')}',
        );
        _pushNotification(
          title: strings.text('pendingDocsNotifTitle'),
          detail: '$pendingDocs ${strings.text('pendingStatus')} (${savedSchemes.length} ${strings.text('savedSchemes')})',
          category: NotificationCategory.pendingDocuments,
          schemeId: target?.id,
        );
      }
    } else {
      await notificationBackend?.cancel(1002);
    }

    if (s.verifiedDeadlinesAlerts && savedSchemes.isNotEmpty) {
      final firstSaved = savedSchemes.first;
      await notificationBackend?.scheduleOneShot(
        id: 1003,
        scheduledAt: DateTime.now().add(const Duration(hours: 6)),
        title: '${strings.text('deadlineNotifTitle')}: ${firstSaved.shortCode}',
        body: '${firstSaved.deadlineInfo} (${firstSaved.verifiedDate}).',
      );
      _pushNotification(
        title: strings.text('deadlineNotifTitle'),
        detail: '${strings.schemeTitle(firstSaved)}: ${firstSaved.deadlineInfo} (${firstSaved.verifiedDate}).',
        category: NotificationCategory.verifiedDeadline,
        schemeId: firstSaved.id,
      );
    } else {
      await notificationBackend?.cancel(1003);
    }

    _persist();
    notifyListeners();
  }

  void _pushNotification({
    required String title,
    required String detail,
    required NotificationCategory category,
    String? schemeId,
  }) {
    _notifications.insert(
      0,
      AppNotificationItem(
        id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        detail: detail,
        category: category,
        timestamp: DateTime.now(),
        read: false,
        schemeId: schemeId,
      ),
    );
    if (_notifications.length > 40) {
      _notifications.removeRange(40, _notifications.length);
    }
  }

  void _notifySavedUpdate(GovernmentScheme scheme, String detail) {
    if (!_notificationSettings.enabled ||
        !_notificationSettings.savedSchemeUpdates) {
      return;
    }
    final strings = AppStrings(_languageCode);
    final title = '${strings.text('savedUpdateNotifPrefix')}: ${scheme.shortCode}';
    _pushNotification(
      title: title,
      detail: detail,
      category: NotificationCategory.savedUpdate,
      schemeId: scheme.id,
    );
    unawaited(
      notificationBackend?.showInstant(
        id: scheme.id.hashCode & 0x7fffffff,
        title: title,
        body: detail,
        payload: scheme.id,
      ),
    );
  }

  void signIn({required String email}) {
    final cleanEmail = email.trim();
    _isSignedIn = true;
    _isGuest = false;
    _userEmail = cleanEmail;
    _userName = cleanEmail.contains('@') ? cleanEmail.split('@').first : 'Citizen';
    notifyListeners();
  }

  void registerUser({
    required String name,
    required String email,
  }) {
    _isSignedIn = true;
    _isGuest = false;
    _userName = name.trim();
    _userEmail = email.trim();
    notifyListeners();
  }

  void continueAsGuest({String displayName = 'Citizen Guest'}) {
    _isSignedIn = true;
    _isGuest = true;
    _userName = displayName.trim().isEmpty ? 'Citizen Guest' : displayName.trim();
    _userEmail = '';
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    _isGuest = false;
    _userName = 'Citizen';
    _userEmail = '';
    notifyListeners();
  }

  void setLanguage(String code) {
    if (!const ['en', 'ta', 'hi'].contains(code) || _languageCode == code) return;
    _languageCode = code;
    _persist();
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _persist();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSearchScope(SearchScope scope) {
    if (_searchScope == scope) return;
    _searchScope = scope;
    notifyListeners();
  }

  void setCategory(SchemeCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setDepartment(String? department) {
    _selectedDepartment = department;
    notifyListeners();
  }

  void resetSearchFilters() {
    _searchQuery = '';
    _searchScope = SearchScope.all;
    _selectedCategory = null;
    _selectedDepartment = null;
    notifyListeners();
  }

  bool isBookmarked(String schemeId) => _bookmarks.containsKey(schemeId);

  BookmarkRecord? bookmarkFor(String schemeId) => _bookmarks[schemeId];

  List<GovernmentScheme> get filteredSchemes {
    final q = _searchQuery.trim().toLowerCase();
    return _schemes.where((scheme) {
      if (_selectedCategory != null && scheme.category != _selectedCategory) {
        return false;
      }
      if (_selectedDepartment != null && scheme.ministry != _selectedDepartment) {
        return false;
      }
      if (q.isEmpty) return true;

      final nameText = '${scheme.title} ${scheme.shortCode}';
      final categoryText = [
        scheme.category.name,
        const AppStrings('en').categoryLabel(scheme.category),
        const AppStrings('ta').categoryLabel(scheme.category),
        const AppStrings('hi').categoryLabel(scheme.category),
      ].join(' ');
      final departmentText = scheme.ministry;
      final keywordText = [
        scheme.benefitHighlight,
        scheme.overview,
        scheme.applicationMode,
        ...scheme.eligibility,
        ...scheme.documents.map((d) => '${d.label} ${d.hint} ${d.example}'),
        ...scheme.examples.map((e) => '${e.title} ${e.profile} ${e.outcome}'),
        ...scheme.nextSteps.map((s) => '${s.title} ${s.detail}'),
        ...scheme.tags,
      ].join(' ');

      final String blob;
      switch (_searchScope) {
        case SearchScope.name:
          blob = nameText;
        case SearchScope.category:
          blob = categoryText;
        case SearchScope.department:
          blob = departmentText;
        case SearchScope.keywords:
          blob = keywordText;
        case SearchScope.all:
          blob = '$nameText $categoryText $departmentText $keywordText';
      }

      final normalized = blob.toLowerCase();
      return q.split(RegExp(r'\s+')).every(normalized.contains);
    }).toList();
  }

  List<GovernmentScheme> schemesInStage(BookmarkStage stage) {
    return _schemes
        .where((s) => _bookmarks[s.id]?.stage == stage)
        .toList();
  }

  bool isChecked(String schemeId, String key) {
    return _checklist[schemeId]?[key] ?? false;
  }

  ({int done, int total, double ratio}) progressFor(GovernmentScheme scheme) {
    final map = _checklist[scheme.id] ?? const {};
    final total = scheme.documents.length + scheme.nextSteps.length;
    var done = 0;
    for (final doc in scheme.documents) {
      if (map['doc:${doc.id}'] == true) done++;
    }
    for (final step in scheme.nextSteps) {
      if (map['step:${step.id}'] == true) done++;
    }
    return (
      done: done,
      total: total,
      ratio: total == 0 ? 0.0 : done / total,
    );
  }

  ({int done, int total, double ratio, bool allCompleted}) docProgressFor(
    GovernmentScheme scheme,
  ) {
    final map = _checklist[scheme.id] ?? const {};
    final total = scheme.documents.length;
    var done = 0;
    for (final doc in scheme.documents) {
      if (map['doc:${doc.id}'] == true) done++;
    }
    return (
      done: done,
      total: total,
      ratio: total == 0 ? 0.0 : done / total,
      allCompleted: total > 0 && done == total,
    );
  }

  ({int done, int total, double ratio}) get overallDocumentProgress {
    var done = 0;
    var total = 0;
    for (final scheme in savedSchemes) {
      final dp = docProgressFor(scheme);
      done += dp.done;
      total += dp.total;
    }
    return (
      done: done,
      total: total,
      ratio: total == 0 ? 0.0 : done / total,
    );
  }

  List<GovernmentScheme> get recentlyViewedSchemes {
    final result = <GovernmentScheme>[];
    for (final id in _recentlyViewedIds) {
      final match = _schemes.where((s) => s.id == id).firstOrNull;
      if (match != null) result.add(match);
    }
    return result;
  }

  void recordRecentlyViewed(GovernmentScheme scheme) {
    if (_recentlyViewedIds.isNotEmpty && _recentlyViewedIds.first == scheme.id) {
      return;
    }
    _recentlyViewedIds.remove(scheme.id);
    _recentlyViewedIds.insert(0, scheme.id);
    if (_recentlyViewedIds.length > 8) {
      _recentlyViewedIds.removeRange(8, _recentlyViewedIds.length);
    }
    _log(scheme.id, 'Viewed ${scheme.title}.');
    _persist();
    notifyListeners();
  }

  ({int done, int total, double ratio, int completedChecklists})
      get overallApplicationProgress {
    var done = 0;
    var total = 0;
    var completedChecklists = 0;
    for (final scheme in savedSchemes) {
      final prog = progressFor(scheme);
      done += prog.done;
      total += prog.total;
      if (prog.total > 0 && prog.done == prog.total) {
        completedChecklists++;
      }
    }
    return (
      done: done,
      total: total,
      ratio: total == 0 ? 0.0 : done / total,
      completedChecklists: completedChecklists,
    );
  }

  void addBookmark(
    GovernmentScheme scheme, {
    BookmarkStage stage = BookmarkStage.saved,
  }) {
    if (_bookmarks.containsKey(scheme.id)) return;
    _bookmarks[scheme.id] = BookmarkRecord(
      schemeId: scheme.id,
      stage: stage,
      note: '',
      updatedAt: DateTime.now(),
    );
    _log(scheme.id, 'Bookmarked ${scheme.title}.');
    _notifySavedUpdate(
      scheme,
      'Bookmarked ${scheme.title} (${scheme.deadlineInfo}).',
    );
    _persist();
    notifyListeners();
  }

  BookmarkRecord? removeBookmark(GovernmentScheme scheme) {
    final removed = _bookmarks.remove(scheme.id);
    if (removed == null) return null;
    _log(scheme.id, 'Removed ${scheme.title} from bookmarks.');
    _persist();
    notifyListeners();
    return removed;
  }

  void restoreBookmark(GovernmentScheme scheme, BookmarkRecord record) {
    _bookmarks[scheme.id] = record.copyWith(updatedAt: DateTime.now());
    _log(scheme.id, 'Restored bookmark for ${scheme.title}.');
    _persist();
    notifyListeners();
  }

  void toggleBookmark(GovernmentScheme scheme) {
    if (_bookmarks.containsKey(scheme.id)) {
      removeBookmark(scheme);
    } else {
      addBookmark(scheme);
    }
  }

  void updateStage(GovernmentScheme scheme, BookmarkStage stage) {
    final existing = _bookmarks[scheme.id];
    if (existing == null) {
      _bookmarks[scheme.id] = BookmarkRecord(
        schemeId: scheme.id,
        stage: stage,
        note: '',
        updatedAt: DateTime.now(),
      );
    } else {
      _bookmarks[scheme.id] = existing.copyWith(
        stage: stage,
        updatedAt: DateTime.now(),
      );
    }
    _log(scheme.id, 'Updated ${scheme.title} stage to ${stage.name}.');
    _notifySavedUpdate(
      scheme,
      'Stage updated to ${stage.name} for ${scheme.title}.',
    );
    _persist();
    notifyListeners();
  }

  void updateNote(GovernmentScheme scheme, String note) {
    final clean = note.trim();
    final existing = _bookmarks[scheme.id];
    if (existing == null) {
      _bookmarks[scheme.id] = BookmarkRecord(
        schemeId: scheme.id,
        stage: BookmarkStage.saved,
        note: clean,
        updatedAt: DateTime.now(),
      );
    } else {
      _bookmarks[scheme.id] = existing.copyWith(
        note: clean,
        updatedAt: DateTime.now(),
      );
    }
    _log(scheme.id, 'Saved note on ${scheme.title}.');
    _persist();
    notifyListeners();
  }

  void toggleChecklist(GovernmentScheme scheme, String itemKey, String label) {
    final map = _checklist.putIfAbsent(scheme.id, () => {});
    final nextVal = !(map[itemKey] ?? false);
    map[itemKey] = nextVal;
    if (nextVal && !_bookmarks.containsKey(scheme.id)) {
      _bookmarks[scheme.id] = BookmarkRecord(
        schemeId: scheme.id,
        stage: BookmarkStage.preparing,
        note: '',
        updatedAt: DateTime.now(),
      );
    }
    _log(
      scheme.id,
      '${nextVal ? 'Completed' : 'Unchecked'} "$label" for ${scheme.title}.',
    );
    if (_notificationSettings.enabled &&
        _notificationSettings.pendingDocumentsAlerts &&
        docProgressFor(scheme).allCompleted) {
      _notifySavedUpdate(
        scheme,
        'All required documents completed for ${scheme.title}!',
      );
    }
    _persist();
    notifyListeners();
  }

  List<({GovernmentScheme scheme, String nextAction})> get pendingActions {
    final list = <({GovernmentScheme scheme, String nextAction})>[];
    for (final scheme in _schemes) {
      final bm = _bookmarks[scheme.id];
      if (bm == null) continue;
      final map = _checklist[scheme.id] ?? const {};
      final pendingDoc = scheme.documents.where((d) => map['doc:${d.id}'] != true).firstOrNull;
      final pendingStep = scheme.nextSteps.where((s) => map['step:${s.id}'] != true).firstOrNull;
      final action = pendingDoc != null
          ? 'Gather document: ${pendingDoc.label}'
          : pendingStep != null
              ? 'Next step: ${pendingStep.title}'
              : 'All items complete — mark Ready or Submitted';
      list.add((scheme: scheme, nextAction: action));
    }
    return list;
  }

  void _log(String schemeId, String message) {
    _activity.insert(
      0,
      ActivityLogItem(
        id: 'act-${DateTime.now().microsecondsSinceEpoch}',
        schemeId: schemeId,
        message: message,
        timestamp: DateTime.now(),
      ),
    );
    if (_activity.length > 50) {
      _activity.removeRange(50, _activity.length);
    }
  }
}
