import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import 'scheme_detail_sheet.dart';

class BookmarksScreen extends StatelessWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const BookmarksScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final stage in BookmarkStage.values) ...[
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: stage == BookmarkStage.ready || stage == BookmarkStage.submitted
                      ? AppPalette.mintTint
                      : AppPalette.skyTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  AppIcons.forStage(stage),
                  size: 18,
                  color: stage == BookmarkStage.ready || stage == BookmarkStage.submitted
                      ? AppPalette.civicGreen
                      : AppPalette.primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${strings.stageLabelFor(stage)} (${store.schemesInStage(stage).length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (store.schemesInStage(stage).isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(strings.text('emptyBookmarks')),
              ),
            )
          else
            for (final scheme in store.schemesInStage(stage))
              _BookmarkStageTile(
                scheme: scheme,
                store: store,
                strings: strings,
              ),
          const SizedBox(height: 16),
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
                    scheme.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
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
