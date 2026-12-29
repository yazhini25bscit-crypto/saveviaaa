import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savevia/app.dart';
import 'package:savevia/models/scheme.dart';
import 'package:savevia/screens/activity_screen.dart';
import 'package:savevia/screens/auth_screens.dart';
import 'package:savevia/screens/bookmarks_screen.dart';
import 'package:savevia/state/eligibility_engine.dart';
import 'package:savevia/state/notification_service.dart';
import 'package:savevia/state/savevia_storage.dart';
import 'package:savevia/state/savevia_store.dart';

void main() {
  test('AuthValidators validate name, email, mobile, and passwords properly', () {
    expect(AuthValidators.validateName('A'), isNotNull);
    expect(AuthValidators.validateName('Priya'), isNull);

    expect(AuthValidators.validateEmail('bad-email'), isNotNull);
    expect(AuthValidators.validateEmail('priya@example.com'), isNull);

    expect(AuthValidators.validateMobile('12345'), isNotNull);
    expect(AuthValidators.validateMobile('9876543210'), isNull);

    expect(AuthValidators.validatePassword('123'), isNotNull);
    expect(AuthValidators.validatePassword('secret123'), isNull);

    expect(AuthValidators.validateConfirmPassword('other', 'secret123'), isNotNull);
    expect(AuthValidators.validateConfirmPassword('secret123', 'secret123'), isNull);
  });

  testWidgets('Savevia splash transitions through 3-screen onboarding to Login and Guest mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const SaveviaApp(
        splashDuration: Duration(milliseconds: 500),
      ),
    );

    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Savevia'), findsOneWidget);
    expect(find.text('Government schemes made simple'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // Onboarding slides 1 -> 2 -> 3
    expect(find.text('Search Schemes Easily'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmark & Verify Eligibility'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Document Checklist & Next Steps'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Arrives at Login screen
    expect(find.text('Welcome to Savevia'), findsOneWidget);

    // Validation triggers on empty Sign In
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required.'), findsOneWidget);

    // Guest login screen flow
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    expect(find.text('Guest Access Mode'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('Enter Savevia as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsAtLeastNWidgets(1));
  });

  testWidgets('Registration and Forgot Password screens validate and function properly', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(store: store, showSplash: false, showOnboarding: false),
    );
    await tester.pumpAndSettle();

    // Navigate to Forgot Password
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsAtLeastNWidgets(1));
    await tester.enterText(find.byType(TextFormField).first, 'citizen@savevia.in');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();
    expect(find.textContaining('citizen@savevia.in'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();

    // Navigate to Registration
    final createLink = find.text('New to Savevia? Create Account');
    await tester.ensureVisible(createLink);
    await tester.tap(createLink);
    await tester.pumpAndSettle();
    expect(find.text('Create Citizen Account'), findsAtLeastNWidgets(1));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ananya');
    await tester.enterText(fields.at(1), 'ananya@savevia.in');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.enterText(fields.at(3), 'savevia123');
    await tester.enterText(fields.at(4), 'savevia123');
    final createBtn = find.text('Create Account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(store.isSignedIn, isTrue);
    expect(store.userName, 'Ananya');
    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsAtLeastNWidgets(1));
  });

  testWidgets('Home dashboard displays search, popular schemes, categories, saved schemes, and notifications', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Popular Schemes'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Saved Schemes (2)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Saved Schemes (2)'), findsOneWidget);

    // Open Notifications & Reminders screen via AppBar bell icon
    await tester.tap(find.byIcon(Icons.notifications_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Scheme Alerts & Reminders'), findsOneWidget);
    expect(find.text('Enable Notifications'), findsOneWidget);
    expect(find.text('Daily Scheme Reminders'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mark all read'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(store.unreadNotificationCount, 0);
  });

  testWidgets('Home Search UI filters live by Name, Department, and Keywords scope chips', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Department'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'National Health Authority');
    await tester.pumpAndSettle();
    expect(find.text('All Schemes (1/6)'), findsOneWidget);
    expect(find.text('Ayushman Bharat — PM-JAY Health Assurance'), findsOneWidget);

    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('All Schemes (6/6)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('All Schemes (6/6)'), findsOneWidget);
  });

  testWidgets('Scheme Details shows benefits, eligibility, documents, application steps, official links, and verification date', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Scroll Popular Schemes into clear view above bottom NavigationBar and open details
    final schemeTarget = find.text('Post-Matric Scholarship for Higher Studies').first;
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(schemeTarget);
    await tester.pumpAndSettle();

    expect(find.text('Last Verified: 29 Dec 2026'), findsAtLeastNWidgets(1));
    final detailScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Scheme Benefits'), 250, scrollable: detailScroll);
    expect(find.text('Scheme Benefits'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Eligibility Rules'), 250, scrollable: detailScroll);
    expect(find.text('Eligibility Rules'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Required Documents'), 250, scrollable: detailScroll);
    expect(find.text('Required Documents'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Application Steps'), 250, scrollable: detailScroll);
    expect(find.text('Application Steps'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Official Links'), 250, scrollable: detailScroll);
    expect(find.text('Official Links'), findsOneWidget);
    expect(find.text('https://scholarships.gov.in'), findsOneWidget);
  });

  testWidgets('Scheme listing cards show name, description, department, eligibility, and bookmark toggle', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Filter to PM-KISAN so its SchemeCard is in clear view
    await tester.enterText(find.byType(TextField).first, 'PM-KISAN');
    await tester.pumpAndSettle();

    expect(find.text('PM-KISAN Farmer Income Support'), findsOneWidget);
    expect(find.text('Ministry of Agriculture & Farmers Welfare'), findsOneWidget);
    expect(
      find.textContaining('Transfers ₹2,000 every four months'),
      findsOneWidget,
    );
    expect(find.text('Eligibility Rules'), findsOneWidget);
    expect(
      find.textContaining('Applicant family holds cultivable agricultural land'),
      findsOneWidget,
    );

    expect(store.isBookmarked('pm-kisan-income-support'), isFalse);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -220));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.pumpAndSettle();
    expect(store.isBookmarked('pm-kisan-income-support'), isTrue);
  });

  testWidgets('Bookmarks screen supports Remove Bookmark with Undo snackbar', (
    WidgetTester tester,
  ) async {
    final storage = MemorySaveviaStorage();
    final store = SaveviaStore(storage: storage);
    await store.loadFromStorage();

    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Schemes (2)'), findsOneWidget);
    expect(find.text('All Stages'), findsOneWidget);

    // Search saved schemes by note/title
    await tester.enterText(find.byType(TextField).first, 'Tehsildar');
    await tester.pumpAndSettle();
    expect(find.text('1/2 shown'), findsOneWidget);
    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsOneWidget);

    // Reset filter and test Stage filter
    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('2/2 shown'), findsOneWidget);

    await tester.tap(find.text('Gathering Docs'));
    await tester.pumpAndSettle();
    expect(find.text('1/2 shown'), findsOneWidget);

    // Remove bookmark and Undo
    final bookmarksScroll = find.descendant(
      of: find.byType(BookmarksScreen),
      matching: find.byType(Scrollable),
    ).first;
    await tester.drag(bookmarksScroll, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(store.bookmarkCount, 1);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.bookmarkCount, 2);
  });

  test('Bookmarks and checklist changes persist across restarts with SharedPreferencesStorage', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorage();

    final firstRun = SaveviaStore(storage: storage);
    await firstRun.loadFromStorage();
    final kisan = firstRun.schemes.firstWhere((s) => s.id == 'pm-kisan-income-support');
    final ayushman = firstRun.schemes.firstWhere((s) => s.id == 'ayushman-health-cover');

    firstRun.addBookmark(kisan, stage: BookmarkStage.ready);
    firstRun.updateNote(kisan, 'Upload Patta extract at CSC');
    firstRun.removeBookmark(ayushman);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final secondRun = SaveviaStore(storage: storage);
    await secondRun.loadFromStorage();

    expect(secondRun.isBookmarked('pm-kisan-income-support'), isTrue);
    expect(secondRun.bookmarkFor('pm-kisan-income-support')?.stage, BookmarkStage.ready);
    expect(secondRun.bookmarkFor('pm-kisan-income-support')?.note, 'Upload Patta extract at CSC');
    expect(secondRun.isBookmarked('ayushman-health-cover'), isFalse);
  });

  test('EligibilityEngine evaluates age, income, occupation, and state accurately', () {
    final store = SaveviaStore();

    // Student with ₹1.8L income in Tamil Nadu qualifies for Post-Matric Scholarship, Ayushman, PMAY-U
    final studentResults = EligibilityEngine.evaluateAll(
      store.schemes,
      const EligibilityProfile(
        age: 20,
        annualIncome: 180000,
        occupation: CitizenOccupation.student,
        state: 'Tamil Nadu',
      ),
    );
    final studentEligibleIds =
        studentResults.where((r) => r.eligible).map((r) => r.scheme.id).toList();
    expect(studentEligibleIds, contains('post-matric-scholarship'));
    expect(studentEligibleIds, contains('ayushman-health-cover'));
    expect(studentResults.first.reason, contains('Tamil Nadu'));

    // Senior citizen 72 with higher income still qualifies for Ayushman 70+
    final seniorResults = EligibilityEngine.evaluateAll(
      store.schemes,
      const EligibilityProfile(
        age: 72,
        annualIncome: 600000,
        occupation: CitizenOccupation.seniorRetired,
        state: 'Maharashtra',
      ),
    );
    final pmJay = seniorResults.firstWhere((r) => r.scheme.id == 'ayushman-health-cover');
    expect(pmJay.eligible, isTrue);
    expect(pmJay.reason, contains('70+'));
  });

  testWidgets('Eligibility Checker screen evaluates profile and lists matching schemes', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Eligibility Checker from Home Dashboard ActionChip
    await tester.tap(find.text('Eligibility Checker'));
    await tester.pumpAndSettle();
    expect(find.text('Check Eligibility'), findsOneWidget);

    await tester.tap(find.text('Check Eligibility'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Eligible Schemes ('), findsOneWidget);
    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsOneWidget);
  });

  testWidgets('Interactive Document Checklist updates completed status and auto-saves progress', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorage();
    final store = SaveviaStore(storage: storage);
    await tester.runAsync(() => store.loadFromStorage());

    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Activity / Document Checklist tab
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(find.text('Activity Tracker'), findsOneWidget);
    expect(find.text('Recently Viewed Schemes'), findsAtLeastNWidgets(1));
    expect(find.text('Application Progress'), findsOneWidget);

    final activityScroll = find.descendant(
      of: find.byType(ActivityScreen),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Valid Family Income Certificate'),
      250,
      scrollable: activityScroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Valid Family Income Certificate')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();

    final beforeDone = store.overallDocumentProgress.done;

    // Toggle a pending document checkbox directly on the checklist tab
    await tester.tap(find.text('Valid Family Income Certificate'));
    await tester.pumpAndSettle();
    expect(store.overallDocumentProgress.done, beforeDone + 1);

    // Reload into a new SaveviaStore instance to verify automatic progress saving
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final reloaded = SaveviaStore(storage: storage);
      await reloaded.loadFromStorage();
      expect(reloaded.isChecked('post-matric-scholarship', 'doc:pms-doc-income'), isTrue);
      expect(reloaded.overallDocumentProgress.done, beforeDone + 1);
    });
  });

  test('Activity Tracker records recently viewed schemes and computes overall application progress', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorage();
    final store = SaveviaStore(storage: storage);
    await store.loadFromStorage();

    final kisan = store.schemes.firstWhere((s) => s.id == 'pm-kisan-income-support');
    store.recordRecentlyViewed(kisan);
    expect(store.recentlyViewedSchemes.first.id, 'pm-kisan-income-support');
    expect(store.overallApplicationProgress.total, greaterThan(0));

    await Future<void>.delayed(const Duration(milliseconds: 20));
    final reloaded = SaveviaStore(storage: storage);
    await reloaded.loadFromStorage();
    expect(reloaded.recentlyViewedSchemes.first.id, 'pm-kisan-income-support');
  });

  test('Automatic Notifications schedule daily, pending docs, deadlines, saved updates, and toggle cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorage();
    final backend = InMemoryNotificationBackend(permissionResult: true);
    final store = SaveviaStore(
      storage: storage,
      notificationBackend: backend,
    );
    await store.loadFromStorage();

    final granted = await store.requestNotificationPermission();
    expect(granted, isTrue);
    expect(store.notificationSettings.permissionGranted, isTrue);
    expect(backend.dailySchedules.length, 1);
    expect(backend.oneShotSchedules.length, 2);

    // Bookmarking triggers instant saved scheme update notification & history entry
    final kisan = store.schemes.firstWhere((s) => s.id == 'pm-kisan-income-support');
    store.addBookmark(kisan);
    expect(backend.shown.length, 1);
    expect(store.notifications.first.title, contains('PM-KISAN'));

    // Disabling notifications cancels all scheduled background notifications
    await store.setNotificationsEnabled(false);
    expect(store.notificationSettings.enabled, isFalse);
    expect(backend.cancelledAll, isTrue);
    expect(backend.dailySchedules, isEmpty);
  });

  testWidgets('Onboarding and Settings language selection switch UI to Tamil and persist across restarts', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorage();
    final store = SaveviaStore(storage: storage);
    await tester.runAsync(() => store.loadFromStorage());

    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: true,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding inline Tamil language selector updates UI immediately
    expect(find.text('Search Schemes Easily'), findsOneWidget);
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('திட்டங்களை எளிதாகத் தேடுங்கள்'), findsOneWidget);
    expect(find.text('அடுத்து'), findsOneWidget);

    // Skip onboarding into Home in Tamil
    await tester.tap(find.text('தவிர்'));
    await tester.pumpAndSettle();
    expect(find.text('பிரபலமான திட்டங்கள்'), findsOneWidget);
    expect(find.text('கல்வி'), findsAtLeastNWidgets(1));

    // Open Settings and switch back to English, verifying immediate update & persistence
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.text('அமைப்புகள்'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsAtLeastNWidgets(1));

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final reloaded = SaveviaStore(storage: storage);
      await reloaded.loadFromStorage();
      expect(reloaded.languageCode, 'en');
    });
  });

  testWidgets('Scheme Comparison compares two schemes by benefits, eligibility, documents, and application process', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.compare_arrows_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Compare Schemes'), findsAtLeastNWidgets(1));
    expect(find.text('Scheme Benefits'), findsOneWidget);

    final compareScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Eligibility Rules'),
      250,
      scrollable: compareScroll,
    );
    expect(find.text('Eligibility Rules'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Required Documents'),
      250,
      scrollable: compareScroll,
    );
    expect(find.text('Required Documents'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Application Process'),
      250,
      scrollable: compareScroll,
    );
    expect(find.text('Application Process'), findsOneWidget);
    expect(find.textContaining('PMS-EDU'), findsAtLeastNWidgets(1));
    expect(find.textContaining('PM-JAY'), findsAtLeastNWidgets(1));
  });

  testWidgets('Application Guidance shows step-by-step instructions with official government portal links', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    final guideBtn = find.text('Application Guidance');
    final activityScroll = find.descendant(
      of: find.byType(ActivityScreen),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(guideBtn, 250, scrollable: activityScroll);
    await tester.tap(guideBtn);
    await tester.pumpAndSettle();

    expect(find.text('Official Government Portals'), findsOneWidget);
    expect(find.text('https://scholarships.gov.in'), findsAtLeastNWidgets(1));
    expect(find.text('https://scholarships.gov.in/otrapplication'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Complete OTR & Bank DBT Check'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Complete OTR & Bank DBT Check'), findsOneWidget);
  });

  testWidgets('Savevia renders blue/white/green UI, switches tabs, and translates EN/TA/HI', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Savevia'), findsAtLeastNWidgets(1));
    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsAtLeastNWidgets(1));

    store.setLanguage('ta');
    await tester.pumpAndSettle();
    expect(find.text('சேவியா (Savevia)'), findsAtLeastNWidgets(1));

    store.setLanguage('hi');
    await tester.pumpAndSettle();
    expect(find.text('सेवविया (Savevia)'), findsAtLeastNWidgets(1));

    store.setLanguage('en');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Schemes (2)'), findsOneWidget);
  });

  test('SaveviaStore searches accurately by name, category, department, and keywords', () {
    final store = SaveviaStore();

    // 1. Search by Name
    store.setSearchScope(SearchScope.name);
    store.setSearchQuery('Sukanya');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'sukanya-girl-education-savings');

    // 2. Search by Category (English & Tamil text)
    store.setSearchScope(SearchScope.category);
    store.setSearchQuery('Healthcare');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'ayushman-health-cover');

    store.setSearchQuery('வேளாண்மை');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'pm-kisan-income-support');

    // 3. Search by Department
    store.setSearchScope(SearchScope.department);
    store.setSearchQuery('National Health Authority');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'ayushman-health-cover');

    // 4. Search by Keywords
    store.setSearchScope(SearchScope.keywords);
    store.setSearchQuery('upi');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'pm-svanidhi-vendor-credit');

    // 5. Department dropdown filter + reset
    store.resetSearchFilters();
    store.setDepartment('Ministry of Agriculture & Farmers Welfare');
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'pm-kisan-income-support');

    store.resetSearchFilters();
    expect(store.filteredSchemes.length, store.schemes.length);
  });

  test('SaveviaStore search, bookmarking, and checklist readiness work cleanly', () {
    final store = SaveviaStore();

    store.setSearchQuery('Tehsildar');
    expect(store.filteredSchemes.length, 2);
    expect(
      store.filteredSchemes.map((s) => s.id),
      containsAll(['post-matric-scholarship', 'pmay-urban-housing']),
    );

    store.setSearchQuery('');
    store.setCategory(SchemeCategory.healthcare);
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'ayushman-health-cover');

    final pmJay = store.filteredSchemes.first;
    final initialActivityCount = store.activity.length;
    store.toggleChecklist(pmJay, 'doc:${pmJay.documents.first.id}', pmJay.documents.first.label);
    final prog = store.progressFor(pmJay);
    expect(prog.done, 1);
    expect(store.activity.length, initialActivityCount + 1);
  });
}
