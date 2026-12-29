import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_strings.dart';
import 'screens/activity_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/directory_screen.dart';
import 'screens/examples_screen.dart';
import 'state/savevia_store.dart';

class SaveviaApp extends StatefulWidget {
  final SaveviaStore? store;

  const SaveviaApp({super.key, this.store});

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  late final SaveviaStore _store;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? SaveviaStore();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final strings = AppStrings(_store.languageCode);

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
          home: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.text('appTitle')),
                  Text(
                    strings.text('tagline'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              actions: [
                PopupMenuButton<String>(
                  tooltip: 'Select Language',
                  icon: const Icon(Icons.translate),
                  onSelected: _store.setLanguage,
                  itemBuilder: (_) => AppStrings.languageNames.entries
                      .map(
                        (e) => PopupMenuItem<String>(
                          value: e.key,
                          child: Row(
                            children: [
                              if (_store.languageCode == e.key)
                                const Icon(Icons.check, size: 18)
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
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                  onPressed: _store.toggleThemeMode,
                ),
              ],
            ),
            body: IndexedStack(
              index: _selectedIndex,
              children: [
                DirectoryScreen(store: _store, strings: strings),
                BookmarksScreen(store: _store, strings: strings),
                ActivityScreen(store: _store, strings: strings),
                ExamplesScreen(store: _store, strings: strings),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore),
                  label: strings.text('navDirectory'),
                ),
                NavigationDestination(
                  icon: Badge(
                    label: Text('${_store.bookmarkCount}'),
                    child: const Icon(Icons.bookmark_outline),
                  ),
                  selectedIcon: Badge(
                    label: Text('${_store.bookmarkCount}'),
                    child: const Icon(Icons.bookmark),
                  ),
                  label: strings.text('navBookmarks'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.checklist_outlined),
                  selectedIcon: const Icon(Icons.checklist),
                  label: strings.text('navActivity'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.lightbulb_outline),
                  selectedIcon: const Icon(Icons.lightbulb),
                  label: strings.text('navExamples'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
