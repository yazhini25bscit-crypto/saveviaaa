import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../state/savevia_store.dart';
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
    final pending = store.pendingActions;
    final history = store.activity;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppPalette.civicGreen),
            const SizedBox(width: 8),
            Text(
              strings.text('pendingActions'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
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
                  item.scheme.title,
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
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
