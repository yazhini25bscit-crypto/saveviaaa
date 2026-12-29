import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_strings.dart';
import 'screens/activity_screen.dart';
import 'screens/auth_screens.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/directory_screen.dart';
import 'screens/eligibility_checker_screen.dart';
import 'screens/examples_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'state/savevia_store.dart';

class SaveviaApp extends StatefulWidget {
  final SaveviaStore? store;
  final bool showSplash;
  final bool showOnboarding;
  final bool showAuth;
  final Duration splashDuration;

  const SaveviaApp({
    super.key,
    this.store,
    this.showSplash = true,
    this.showOnboarding = true,
    this.showAuth = true,
    this.splashDuration = const Duration(milliseconds: 1800),
  });

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  late final SaveviaStore _store;
  late bool _showingSplash;
  late bool _showingOnboarding;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? SaveviaStore();
    _showingSplash = widget.showSplash;
    _showingOnboarding = widget.showOnboarding;
    if (!widget.showAuth && !_store.isSignedIn) {
      _store.continueAsGuest();
    }
  }

  void _openNotificationsSheet(BuildContext context, AppStrings strings) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: _store,
        builder: (_, _) {
          final items = _store.notifications;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.text('notificationsTitle'),
                          style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      if (_store.unreadNotificationCount > 0)
                        TextButton(
                          onPressed: _store.markAllNotificationsRead,
                          child: Text(strings.text('markAllRead')),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final n in items)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          n.read
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_rounded,
                          color: n.read
                              ? Theme.of(ctx).colorScheme.onSurfaceVariant
                              : AppPalette.civicGreen,
                        ),
                        title: Text(
                          n.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(n.detail),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final strings = AppStrings(_store.languageCode);

        final tabs = [
          DirectoryScreen(
            key: const ValueKey('tab-directory'),
            store: _store,
            strings: strings,
            onOpenBookmarksTab: () => setState(() => _selectedIndex = 1),
          ),
          BookmarksScreen(
            key: const ValueKey('tab-bookmarks'),
            store: _store,
            strings: strings,
          ),
          ActivityScreen(
            key: const ValueKey('tab-activity'),
            store: _store,
            strings: strings,
          ),
          ExamplesScreen(
            key: const ValueKey('tab-examples'),
            store: _store,
            strings: strings,
          ),
        ];

        return MaterialApp(
          title: strings.text('appTitle'),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _store.themeMode,
          locale: Locale(_store.languageCode),
          supportedLocales: const [
            Locale('en'),
            Locale('ta'),
            Locale('hi'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _showingSplash
                ? SplashScreen(
                    key: const ValueKey('savevia-splash'),
                    displayDuration: widget.splashDuration,
                    onFinished: () => setState(() => _showingSplash = false),
                  )
                : _showingOnboarding
                    ? OnboardingScreen(
                        key: const ValueKey('savevia-onboarding'),
                        strings: strings,
                        onLanguageChanged: _store.setLanguage,
                        onComplete: () => setState(() => _showingOnboarding = false),
                      )
                    : !_store.isSignedIn
                        ? LoginScreen(
                            key: const ValueKey('savevia-login'),
                            store: _store,
                            strings: strings,
                          )
                        : Scaffold(
                            key: const ValueKey('savevia-home'),
                            appBar: AppBar(
                              title: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      gradient: AppGradients.actionButton,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.bookmark_added_rounded,
                                      color: AppPalette.crispWhite,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      strings.text('appTitle'),
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                Builder(
                                  builder: (navCtx) => IconButton(
                                    tooltip: strings.text('eligibilityChecker'),
                                    icon: const Icon(Icons.verified_user_rounded),
                                    onPressed: () {
                                      Navigator.of(navCtx).push(
                                        buildSmoothRoute(
                                          EligibilityCheckerScreen(store: _store),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Builder(
                                  builder: (sheetContext) => IconButton(
                                    tooltip: strings.text('notificationsTitle'),
                                    icon: Badge(
                                      isLabelVisible: _store.unreadNotificationCount > 0,
                                      backgroundColor: AppPalette.civicGreen,
                                      label: Text('${_store.unreadNotificationCount}'),
                                      child: const Icon(Icons.notifications_rounded),
                                    ),
                                    onPressed: () => _openNotificationsSheet(
                                      sheetContext,
                                      strings,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Select Language',
                                  icon: const Icon(Icons.translate_rounded),
                                  onSelected: _store.setLanguage,
                                  itemBuilder: (_) => AppStrings.languageNames.entries
                                      .map(
                                        (e) => PopupMenuItem<String>(
                                          value: e.key,
                                          child: Row(
                                            children: [
                                              if (_store.languageCode == e.key)
                                                const Icon(
                                                  Icons.check_rounded,
                                                  size: 18,
                                                  color: AppPalette.civicGreen,
                                                )
                                              else
                                                const SizedBox(width: 18),
                                              const SizedBox(width: 8),
                                              Text(e.value),
                                            ],
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                IconButton(
                                  tooltip: 'Toggle Theme',
                                  icon: Icon(
                                    _store.themeMode == ThemeMode.dark
                                        ? Icons.light_mode_rounded
                                        : Icons.dark_mode_rounded,
                                  ),
                                  onPressed: _store.toggleThemeMode,
                                ),
                                if (widget.showAuth)
                                  IconButton(
                                    tooltip: strings.text('signOut'),
                                    icon: const Icon(Icons.logout_rounded),
                                    onPressed: _store.signOut,
                                  ),
                              ],
                            ),
                            body: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.02, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                              child: tabs[_selectedIndex],
                            ),
                            bottomNavigationBar: NavigationBar(
                              selectedIndex: _selectedIndex,
                              onDestinationSelected: (idx) =>
                                  setState(() => _selectedIndex = idx),
                              destinations: [
                                NavigationDestination(
                                  icon: const Icon(Icons.home_outlined),
                                  selectedIcon: const Icon(Icons.home_rounded),
                                  label: strings.text('navHome'),
                                ),
                                NavigationDestination(
                                  icon: Badge(
                                    backgroundColor: AppPalette.civicGreen,
                                    label: Text('${_store.bookmarkCount}'),
                                    child: const Icon(Icons.bookmark_outline_rounded),
                                  ),
                                  selectedIcon: Badge(
                                    backgroundColor: AppPalette.civicGreen,
                                    label: Text('${_store.bookmarkCount}'),
                                    child: const Icon(Icons.bookmark_rounded),
                                  ),
                                  label: strings.text('navBookmarks'),
                                ),
                                NavigationDestination(
                                  icon: const Icon(Icons.checklist_outlined),
                                  selectedIcon: const Icon(Icons.checklist_rounded),
                                  label: strings.text('navActivity'),
                                ),
                                NavigationDestination(
                                  icon: const Icon(Icons.lightbulb_outline_rounded),
                                  selectedIcon: const Icon(Icons.lightbulb_rounded),
                                  label: strings.text('navExamples'),
                                ),
                              ],
                            ),
                          ),
          ),
        );
      },
    );
  }
}
