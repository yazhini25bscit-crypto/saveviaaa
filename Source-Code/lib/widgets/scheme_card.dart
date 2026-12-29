import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bookmarked = store.isBookmarked(scheme.id);
    final bookmark = store.bookmarkFor(scheme.id);
    final progress = store.progressFor(scheme);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: bookmarked
              ? AppPalette.civicGreen.withValues(alpha: 0.85)
              : colorScheme.outlineVariant.withValues(alpha: 0.7),
          width: bookmarked ? 1.7 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (bookmarked ? AppPalette.civicGreen : AppPalette.primaryBlue)
                .withValues(alpha: theme.brightness == Brightness.dark ? 0.14 : 0.07),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppGradients.actionButton,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppIcons.forCategory(scheme.category),
                    color: AppPalette.crispWhite,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _PillTag(
                            label: strings.categoryLabel(scheme.category),
                            color: AppPalette.primaryBlue,
                          ),
                          _PillTag(
                            label: scheme.shortCode,
                            color: colorScheme.onSurfaceVariant,
                            subtle: true,
                          ),
                          if (bookmark != null)
                            _PillTag(
                              label: strings.stageLabelFor(bookmark.stage),
                              color: AppPalette.civicGreen,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.schemeTitle(scheme),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: bookmarked
                      ? strings.text('bookmarked')
                      : strings.text('bookmark'),
                  onPressed: () => store.toggleBookmark(scheme),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      key: ValueKey<bool>(bookmarked),
                      color: bookmarked
                          ? AppPalette.civicGreen
                          : AppPalette.primaryBlue,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.account_balance_rounded,
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    scheme.ministry,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppGradients.benefitPanel(theme.brightness),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppPalette.civicGreen.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 18,
                    color: AppPalette.civicGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      scheme.benefitHighlight,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.brightness == Brightness.dark
                            ? AppPalette.crispWhite
                            : AppPalette.deepBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              scheme.overview,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.88),
              ),
            ),
            if (scheme.eligibility.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.skyTint.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.14 : 0.7,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppPalette.primaryBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 16,
                      color: AppPalette.primaryBlue,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('eligibility'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.brightness == Brightness.dark
                                  ? colorScheme.primary
                                  : AppPalette.deepBlue,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            scheme.eligibility.first,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (bookmarked || progress.done > 0) ...[
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress.ratio),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (context, animatedRatio, _) {
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${strings.text('readiness')}: ${progress.done}/${progress.total}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${(animatedRatio * 100).round()}%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppPalette.civicGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: animatedRatio,
                          minHeight: 7,
                          color: AppPalette.civicGreen,
                          backgroundColor:
                              AppPalette.primaryBlue.withValues(alpha: 0.14),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    scheme.deadlineInfo,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.actionButton,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FilledButton.icon(
                    onPressed: onOpenGuide,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: AppPalette.crispWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.checklist_rounded, size: 18),
                    label: Text(strings.text('openGuide')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  final String label;
  final Color color;
  final bool subtle;

  const _PillTag({
    required this.label,
    required this.color,
    this.subtle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: subtle ? 0.1 : 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
