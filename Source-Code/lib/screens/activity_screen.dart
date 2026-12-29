import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../state/savevia_store.dart';
import 'application_guidance_screen.dart';
import 'scheme_detail_sheet.dart';

class ActivityScreen extends StatelessWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const ActivityScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final saved = store.savedSchemes;
    final overallDocs = store.overallDocumentProgress;
    final appProgress = store.overallApplicationProgress;
    final recentlyViewed = store.recentlyViewedSchemes;
    final pending = store.pendingActions;
    final history = store.activity;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Activity Tracker Summary Dashboard
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppGradients.heroBanner,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.insights_rounded,
                    color: AppPalette.crispWhite,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.text('activityTrackerTitle'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppPalette.crispWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${(appProgress.ratio * 100).round()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppPalette.crispWhite,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TrackerMetricTile(
                      icon: Icons.bookmark_added_rounded,
                      value: '${store.bookmarkCount}',
                      label: strings.text('navBookmarks'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TrackerMetricTile(
                      icon: Icons.checklist_rounded,
                      value: '${overallDocs.done}/${overallDocs.total}',
                      label: strings.text('completedChecklistsLabel'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TrackerMetricTile(
                      icon: Icons.visibility_rounded,
                      value: '${recentlyViewed.length}',
                      label: strings.text('recentlyViewedTitle'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: appProgress.ratio),
                duration: const Duration(milliseconds: 300),
                builder: (context, val, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 7,
                    color: AppPalette.crispWhite,
                    backgroundColor: AppPalette.crispWhite.withValues(alpha: 0.25),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${strings.text('applicationProgressTitle')}: ${appProgress.done}/${appProgress.total} • ${strings.text('autoSavedProgress')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppPalette.crispWhite.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recently Viewed Schemes
        Row(
          children: [
            const Icon(Icons.history_toggle_off_rounded, color: AppPalette.primaryBlue),
            const SizedBox(width: 8),
            Text(
              strings.text('recentlyViewedTitle'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (recentlyViewed.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(strings.text('noRecentlyViewed')),
            ),
          )
        else
          SizedBox(
            height: 102,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recentlyViewed.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final scheme = recentlyViewed[idx];
                final prog = store.progressFor(scheme);
                return SizedBox(
                  width: 220,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          buildSmoothRoute(
                            SchemeDetailScreen(scheme: scheme, store: store),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  AppIcons.forCategory(scheme.category),
                                  size: 16,
                                  color: AppPalette.primaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    scheme.shortCode,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.civicGreen,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(prog.ratio * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              strings.schemeTitle(scheme),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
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
        const SizedBox(height: 16),

        // Application Progress per Bookmarked Scheme
        Row(
          children: [
            const Icon(Icons.trending_up_rounded, color: AppPalette.civicGreen),
            const SizedBox(width: 8),
            Text(
              strings.text('applicationProgressTitle'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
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
          for (final scheme in saved)
            Builder(
              builder: (context) {
                final bm = store.bookmarkFor(scheme.id)!;
                final prog = store.progressFor(scheme);
                final docProg = store.docProgressFor(scheme);
                final stepsDone = prog.done - docProg.done;
                final stepsTotal = prog.total - docProg.total;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                strings.schemeTitle(scheme),
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(strings.stageLabelFor(bm.stage)),
                              backgroundColor: AppPalette.mintTint,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: prog.ratio,
                          minHeight: 7,
                          color: AppPalette.civicGreen,
                          backgroundColor: AppPalette.primaryBlue.withValues(alpha: 0.14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${strings.text('requirements')}: ${docProg.done}/${docProg.total} • ${strings.text('stepsDoneLabel')}: $stepsDone/$stepsTotal (${(prog.ratio * 100).round()}%)',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        const SizedBox(height: 14),

        // Interactive Document Checklist Section
        Row(
          children: [
            const Icon(Icons.checklist_rounded, color: AppPalette.primaryBlue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                strings.text('documentChecklistTitle'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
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
          for (final scheme in saved) ...[
            Builder(
              builder: (context) {
                final docProgress = store.docProgressFor(scheme);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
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
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: docProgress.allCompleted
                                    ? AppPalette.mintTint
                                    : AppPalette.skyTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                docProgress.allCompleted
                                    ? strings.text('completedStatus')
                                    : '${docProgress.done}/${docProgress.total}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: docProgress.allCompleted
                                      ? AppPalette.civicGreen
                                      : AppPalette.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        for (final doc in scheme.documents)
                          Material(
                            color: Colors.transparent,
                            child: CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppPalette.civicGreen,
                              value: store.isChecked(scheme.id, 'doc:${doc.id}'),
                              onChanged: (_) => store.toggleChecklist(
                                scheme,
                                'doc:${doc.id}',
                                doc.label,
                              ),
                              title: Text(
                                doc.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  decoration: store.isChecked(scheme.id, 'doc:${doc.id}')
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(doc.example),
                              secondary: Text(
                                store.isChecked(scheme.id, 'doc:${doc.id}')
                                    ? strings.text('completedStatus')
                                    : strings.text('pendingStatus'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: store.isChecked(scheme.id, 'doc:${doc.id}')
                                      ? AppPalette.civicGreen
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        if (docProgress.allCompleted)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: AppPalette.civicGreen,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  strings.text('allDocsCompleted'),
                                  style: const TextStyle(
                                    color: AppPalette.civicGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],

        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppPalette.civicGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                strings.text('pendingActions'),
                style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  buildSmoothRoute(
                    ApplicationGuidanceScreen(store: store),
                  ),
                );
              },
              icon: const Icon(Icons.assistant_direction_rounded, size: 18),
              label: Text(strings.text('applicationGuidance')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (pending.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(strings.text('emptyBookmarks')),
            ),
          )
        else
          for (final item in pending)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppGradients.actionButton,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.task_alt_rounded,
                    color: AppPalette.crispWhite,
                    size: 20,
                  ),
                ),
                title: Text(
                  strings.schemeTitle(item.scheme),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(item.nextAction),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppPalette.primaryBlue,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    buildSmoothRoute(
                      SchemeDetailScreen(
                        scheme: item.scheme,
                        store: store,
                      ),
                    ),
                  );
                },
              ),
            ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.history_rounded, color: AppPalette.primaryBlue),
            const SizedBox(width: 8),
            Text(
              strings.text('recentActivity'),
              style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final entry in history)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppPalette.skyTint,
                child: const Icon(
                  Icons.check_rounded,
                  color: AppPalette.primaryBlue,
                  size: 18,
                ),
              ),
              title: Text(entry.message),
              subtitle: Text(
                '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}',
              ),
            ),
          ),
      ],
    );
  }
}

class _TrackerMetricTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _TrackerMetricTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.crispWhite.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppPalette.crispWhite),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppPalette.crispWhite,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppPalette.crispWhite.withValues(alpha: 0.9),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
