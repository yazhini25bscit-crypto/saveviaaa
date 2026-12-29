import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import '../widgets/scheme_card.dart';
import 'scheme_detail_sheet.dart';

class DirectoryScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const DirectoryScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.store.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final strings = widget.strings;
    final schemes = store.filteredSchemes;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppGradients.heroBanner,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppPalette.primaryBlue.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppPalette.crispWhite.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.bookmarks_rounded,
                      color: AppPalette.crispWhite,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.text('appTitle'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppPalette.crispWhite,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          strings.text('tagline'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppPalette.crispWhite.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroMetricChip(
                    icon: Icons.bookmark_added_rounded,
                    label: '${store.bookmarkCount} ${strings.text('navBookmarks')}',
                  ),
                  _HeroMetricChip(
                    icon: Icons.assignment_turned_in_rounded,
                    label: '${store.pendingActions.length} ${strings.text('pendingActions')}',
                  ),
                  _HeroMetricChip(
                    icon: Icons.translate_rounded,
                    label: AppStrings.languageNames[store.languageCode] ?? 'English',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchController,
          onChanged: store.setSearchQuery,
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppPalette.primaryBlue,
            ),
            suffixIcon: store.searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      store.setSearchQuery('');
                    },
                  )
                : null,
            hintText: strings.text('searchHint'),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: const Icon(Icons.apps_rounded, size: 17),
                  label: Text(strings.text('allCategories')),
                  selected: store.selectedCategory == null,
                  selectedColor: AppPalette.skyTint,
                  checkmarkColor: AppPalette.primaryBlue,
                  onSelected: (_) => store.setCategory(null),
                ),
              ),
              for (final cat in SchemeCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(
                      AppIcons.forCategory(cat),
                      size: 17,
                      color: store.selectedCategory == cat
                          ? AppPalette.civicGreen
                          : AppPalette.primaryBlue,
                    ),
                    label: Text(strings.categoryLabel(cat)),
                    selected: store.selectedCategory == cat,
                    selectedColor: AppPalette.mintTint,
                    checkmarkColor: AppPalette.civicGreen,
                    onSelected: (_) => store.setCategory(
                      store.selectedCategory == cat ? null : cat,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: schemes.isEmpty
              ? Card(
                  key: const ValueKey('empty'),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 38,
                          color: AppPalette.primaryBlue,
                        ),
                        const SizedBox(height: 8),
                        Text(strings.text('emptySearch')),
                      ],
                    ),
                  ),
                )
              : Column(
                  key: ValueKey('list-${schemes.length}-${store.selectedCategory?.name ?? 'all'}'),
                  children: [
                    for (final scheme in schemes) ...[
                      SchemeCard(
                        scheme: scheme,
                        store: store,
                        strings: strings,
                        onOpenGuide: () {
                          Navigator.of(context).push(
                            buildSmoothRoute(
                              SchemeDetailScreen(
                                scheme: scheme,
                                store: store,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _HeroMetricChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroMetricChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppPalette.crispWhite.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppPalette.crispWhite),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppPalette.crispWhite,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
