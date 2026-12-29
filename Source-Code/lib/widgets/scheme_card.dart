import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';

class SchemeCard extends StatelessWidget {
  final GovernmentScheme scheme;
  final SaveviaStore store;
  final AppStrings strings;
  final VoidCallback onOpenGuide;

  const SchemeCard({
    super.key,
    required this.scheme,
    required this.store,
    required this.strings,
    required this.onOpenGuide,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bookmarked = store.isBookmarked(scheme.id);
    final bookmark = store.bookmarkFor(scheme.id);
    final progress = store.progressFor(scheme);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: bookmarked ? colorScheme.primary : colorScheme.outlineVariant,
          width: bookmarked ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Chip(
                        label: Text(strings.categoryLabel(scheme.category)),
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        label: Text(scheme.shortCode),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (bookmark != null)
                        Chip(
                          label: Text(strings.stageLabelFor(bookmark.stage)),
                          backgroundColor: colorScheme.primaryContainer,
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: bookmarked ? strings.text('bookmarked') : strings.text('bookmark'),
                  icon: Icon(
                    bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: bookmarked ? colorScheme.primary : null,
                  ),
                  onPressed: () => store.toggleBookmark(scheme),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              scheme.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              scheme.ministry,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                scheme.benefitHighlight,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSecondaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Text(scheme.overview, style: Theme.of(context).textTheme.bodyMedium),
            if (bookmarked || progress.done > 0) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${strings.text('readiness')}: ${progress.done}/${progress.total}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Text(
                    '${(progress.ratio * 100).round()}%',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: progress.ratio),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    scheme.deadlineInfo,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onOpenGuide,
                  icon: const Icon(Icons.checklist_rounded, size: 18),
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
