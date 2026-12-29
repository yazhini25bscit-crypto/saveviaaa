import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import '../widgets/scheme_card.dart';
import 'eligibility_checker_screen.dart';
import 'scheme_detail_sheet.dart';

class DirectoryScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;
  final VoidCallback? onOpenBookmarksTab;

  const DirectoryScreen({
    super.key,
    required this.store,
    required this.strings,
    this.onOpenBookmarksTab,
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

  void _openScheme(GovernmentScheme scheme) {
    Navigator.of(context).push(
      buildSmoothRoute(
        SchemeDetailScreen(
          scheme: scheme,
          store: widget.store,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final strings = widget.strings;
    final schemes = store.filteredSchemes;
    final popular = store.popularSchemes;
    final saved = store.savedSchemes;
    final theme = Theme.of(context);
    final isFiltered = store.searchQuery.trim().isNotEmpty ||
        store.selectedCategory != null ||
        store.selectedDepartment != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Welcome Hero Dashboard Banner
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
                          '${strings.text('welcomeUser')}, ${store.userName}',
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
                    label: '${store.bookmarkCount} ${strings.text('stage_saved')}',
                  ),
                  _HeroMetricChip(
                    icon: Icons.assignment_turned_in_rounded,
                    label: '${store.pendingActions.length} ${strings.text('navActivity')}',
                  ),
                  _HeroActionPill(
                    icon: Icons.verified_user_rounded,
                    label: strings.text('eligibilityChecker'),
                    onTap: () {
                      Navigator.of(context).push(
                        buildSmoothRoute(
                          EligibilityCheckerScreen(store: store),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Search Bar + Compact Department Filter + Scope Chips (Name, Category, Department, Keywords)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: store.setSearchQuery,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppPalette.primaryBlue,
                  ),
                  suffixIcon: store.searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: strings.text('clear'),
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
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String?>(
              tooltip: strings.text('filterByDepartment'),
              onSelected: store.setDepartment,
              itemBuilder: (_) => [
                PopupMenuItem<String?>(
                  value: null,
                  child: Text(strings.text('allCategories')),
                ),
                for (final dept in store.departments)
                  PopupMenuItem<String?>(
                    value: dept,
                    child: Text(dept),
                  ),
              ],
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: store.selectedDepartment != null
                      ? AppPalette.mintTint
                      : theme.cardTheme.color ?? theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: store.selectedDepartment != null
                        ? AppPalette.civicGreen
                        : theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Icon(
                  Icons.account_balance_rounded,
                  color: store.selectedDepartment != null
                      ? AppPalette.civicGreen
                      : AppPalette.primaryBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  '${strings.text('searchByLabel')}:',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final scope in SearchScope.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(strings.searchScopeLabel(scope)),
                    selected: store.searchScope == scope,
                    selectedColor: AppPalette.skyTint,
                    onSelected: (_) => store.setSearchScope(scope),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Categories Section
        _SectionHeader(
          icon: Icons.grid_view_rounded,
          title: strings.text('categoriesTitle'),
          trailing: store.selectedCategory != null
              ? TextButton(
                  onPressed: () => store.setCategory(null),
                  child: Text(strings.text('allCategories')),
                )
              : null,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SchemeCategory.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final cat = SchemeCategory.values[idx];
              final selected = store.selectedCategory == cat;
              final count = store.countForCategory(cat);
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => store.setCategory(selected ? null : cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 132,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? AppGradients.actionButton
                        : AppGradients.benefitPanel(theme.brightness),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? AppPalette.civicGreen
                          : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            AppIcons.forCategory(cat),
                            size: 22,
                            color: selected
                                ? AppPalette.crispWhite
                                : AppPalette.primaryBlue,
                          ),
                          Text(
                            '$count',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: selected
                                  ? AppPalette.crispWhite
                                  : AppPalette.civicGreen,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        strings.categoryLabel(cat),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: selected
                              ? AppPalette.crispWhite
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        if (!isFiltered) ...[
          const SizedBox(height: 18),
          // Popular Schemes Section
          _SectionHeader(
            icon: Icons.trending_up_rounded,
            title: strings.text('popularSchemes'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: popular.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, idx) {
                final scheme = popular[idx];
                final bookmarked = store.isBookmarked(scheme.id);
                return SizedBox(
                  width: 268,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openScheme(scheme),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.actionButton,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    AppIcons.forCategory(scheme.category),
                                    color: AppPalette.crispWhite,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    scheme.shortCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.primaryBlue,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    bookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_outline_rounded,
                                    color: bookmarked
                                        ? AppPalette.civicGreen
                                        : AppPalette.primaryBlue,
                                  ),
                                  onPressed: () => store.toggleBookmark(scheme),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              strings.schemeTitle(scheme),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppGradients.benefitPanel(theme.brightness),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                scheme.benefitHighlight,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.civicGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),
          // Saved Schemes Section
          _SectionHeader(
            icon: Icons.bookmark_added_rounded,
            title: '${strings.text('savedSchemes')} (${saved.length})',
            trailing: widget.onOpenBookmarksTab != null
                ? TextButton(
                    onPressed: widget.onOpenBookmarksTab,
                    child: Text(strings.text('viewAll')),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (saved.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(strings.text('emptyBookmarks')),
              ),
            )
          else
            for (final scheme in saved.take(2))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppPalette.mintTint,
                    child: Icon(
                      AppIcons.forCategory(scheme.category),
                      color: AppPalette.civicGreen,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    strings.schemeTitle(scheme),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${strings.text('readiness')}: ${store.progressFor(scheme).done}/${store.progressFor(scheme).total}',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppPalette.primaryBlue,
                  ),
                  onTap: () => _openScheme(scheme),
                ),
              ),
        ],

        const SizedBox(height: 18),
        _SectionHeader(
          icon: Icons.explore_rounded,
          title: '${strings.text('allSchemes')} (${schemes.length}/${store.schemes.length})',
          trailing: isFiltered
              ? TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    store.resetSearchFilters();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(strings.text('resetFilters')),
                )
              : null,
        ),
        const SizedBox(height: 10),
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
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            _searchController.clear();
                            store.resetSearchFilters();
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(strings.text('resetFilters')),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  key: ValueKey(
                    'list-${schemes.length}-${store.selectedCategory?.name ?? 'all'}-${store.searchScope.name}-${store.selectedDepartment ?? 'all'}',
                  ),
                  children: [
                    for (final scheme in schemes) ...[
                      SchemeCard(
                        scheme: scheme,
                        store: store,
                        strings: strings,
                        onOpenGuide: () => _openScheme(scheme),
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

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppPalette.primaryBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _HeroActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeroActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.crispWhite,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppPalette.primaryBlue),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppPalette.deepBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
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
