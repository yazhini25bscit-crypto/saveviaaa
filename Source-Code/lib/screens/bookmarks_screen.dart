import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import 'scheme_detail_sheet.dart';

class BookmarksScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const BookmarksScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  BookmarkStage? _stageFilter;
  SchemeCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovernmentScheme> _filteredSavedSchemes() {
    final q = _query.trim().toLowerCase();
    return widget.store.savedSchemes.where((scheme) {
      final bm = widget.store.bookmarkFor(scheme.id);
      if (bm == null) return false;
      if (_stageFilter != null && bm.stage != _stageFilter) return false;
      if (_categoryFilter != null && scheme.category != _categoryFilter) {
        return false;
      }
      if (q.isEmpty) return true;

      final blob = [
        scheme.title,
        scheme.shortCode,
        scheme.ministry,
        scheme.overview,
        bm.note,
        ...scheme.tags,
      ].join(' ').toLowerCase();
      return q.split(RegExp(r'\s+')).every(blob.contains);
    }).toList();
  }

  Future<void> _confirmClearAll(List<GovernmentScheme> saved) async {
    final strings = widget.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.text('clearAll')),
        content: Text(strings.text('clearAllConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.text('clearAll')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    for (final scheme in List<GovernmentScheme>.from(saved)) {
      widget.store.removeBookmark(scheme);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final strings = widget.strings;
    final theme = Theme.of(context);
    final allSaved = store.savedSchemes;
    final filtered = _filteredSavedSchemes();
    final hasFilter = _query.trim().isNotEmpty ||
        _stageFilter != null ||
        _categoryFilter != null;

    final stagesToRender = _stageFilter != null
        ? [_stageFilter!]
        : BookmarkStage.values;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Saved Schemes Header Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppGradients.heroBanner,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.crispWhite.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bookmarks_rounded,
                  color: AppPalette.crispWhite,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${strings.text('savedSchemes')} (${allSaved.length})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppPalette.crispWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${filtered.length}/${allSaved.length} ${strings.text('shownLabel')}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppPalette.crispWhite.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              if (allSaved.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _confirmClearAll(allSaved),
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.crispWhite,
                  ),
                  icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                  label: Text(strings.text('clearAll')),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Search Bar for Saved Schemes
        TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _query = val),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppPalette.primaryBlue,
            ),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    tooltip: strings.text('clear'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
            hintText: strings.text('savedSearchHint'),
          ),
        ),
        const SizedBox(height: 10),

        // Stage Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(strings.text('allStages')),
                  selected: _stageFilter == null,
                  selectedColor: AppPalette.skyTint,
                  onSelected: (_) => setState(() => _stageFilter = null),
                ),
              ),
              for (final stage in BookmarkStage.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      AppIcons.forStage(stage),
                      size: 16,
                      color: _stageFilter == stage
                          ? AppPalette.civicGreen
                          : AppPalette.primaryBlue,
                    ),
                    label: Text(strings.stageLabelFor(stage)),
                    selected: _stageFilter == stage,
                    selectedColor: AppPalette.mintTint,
                    onSelected: (_) => setState(
                      () => _stageFilter = _stageFilter == stage ? null : stage,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(strings.text('allCategories')),
                  selected: _categoryFilter == null,
                  selectedColor: AppPalette.skyTint,
                  onSelected: (_) => setState(() => _categoryFilter = null),
                ),
              ),
              for (final cat in SchemeCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      AppIcons.forCategory(cat),
                      size: 15,
                      color: AppPalette.primaryBlue,
                    ),
                    label: Text(strings.categoryLabel(cat)),
                    selected: _categoryFilter == cat,
                    selectedColor: AppPalette.mintTint,
                    onSelected: (_) => setState(
                      () => _categoryFilter = _categoryFilter == cat ? null : cat,
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (hasFilter) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _query = '';
                  _stageFilter = null;
                  _categoryFilter = null;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(strings.text('resetFilters')),
            ),
          ),
        ],
        const SizedBox(height: 10),

        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    size: 36,
                    color: AppPalette.primaryBlue,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hasFilter
                        ? strings.text('emptySearch')
                        : strings.text('emptyBookmarks'),
                  ),
                ],
              ),
            ),
          )
        else
          for (final stage in stagesToRender) ...[
            Builder(
              builder: (context) {
                final stageItems = filtered
                    .where((s) => store.bookmarkFor(s.id)?.stage == stage)
                    .toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: stage == BookmarkStage.ready ||
                                    stage == BookmarkStage.submitted
                                ? AppPalette.mintTint
                                : AppPalette.skyTint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            AppIcons.forStage(stage),
                            size: 18,
                            color: stage == BookmarkStage.ready ||
                                    stage == BookmarkStage.submitted
                                ? AppPalette.civicGreen
                                : AppPalette.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${strings.stageLabelFor(stage)} (${stageItems.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (stageItems.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(strings.text('emptyBookmarks')),
                        ),
                      )
                    else
                      for (final scheme in stageItems)
                        _BookmarkStageTile(
                          scheme: scheme,
                          store: store,
                          strings: strings,
                        ),
                    const SizedBox(height: 14),
                  ],
                );
              },
            ),
          ],
      ],
    );
  }
}

class _BookmarkStageTile extends StatelessWidget {
  final GovernmentScheme scheme;
  final SaveviaStore store;
  final AppStrings strings;

  const _BookmarkStageTile({
    required this.scheme,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final bookmark = store.bookmarkFor(scheme.id);
    final progress = store.progressFor(scheme);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AppIcons.forCategory(scheme.category),
                  color: AppPalette.primaryBlue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.schemeTitle(scheme),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              scheme.ministry,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress.ratio),
              duration: const Duration(milliseconds: 300),
              builder: (context, val, _) => LinearProgressIndicator(
                value: val,
                minHeight: 6,
                color: AppPalette.civicGreen,
                backgroundColor: AppPalette.primaryBlue.withValues(alpha: 0.14),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${strings.text('readiness')}: ${progress.done}/${progress.total}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (bookmark != null && bookmark.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppGradients.benefitPanel(Theme.of(context).brightness),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  bookmark.note,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    final removed = store.removeBookmark(scheme);
                    if (removed == null) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${scheme.title}: ${strings.text('bookmarkRemoved')}'),
                        action: SnackBarAction(
                          label: strings.text('undo'),
                          onPressed: () => store.restoreBookmark(scheme, removed),
                        ),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.bookmark_remove_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  label: Text(
                    strings.text('removeBookmark'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(context).push(
                      buildSmoothRoute(
                        SchemeDetailScreen(
                          scheme: scheme,
                          store: store,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: Text(strings.text('openGuide')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
