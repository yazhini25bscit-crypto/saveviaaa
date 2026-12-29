import 'package:material_ui/material_ui.dart';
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
        Text(
          strings.text('pendingActions'),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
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
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.task_alt),
                title: Text(item.scheme.title),
                subtitle: Text(item.nextAction),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SchemeDetailScreen(
                        scheme: item.scheme,
                        store: store,
                      ),
                    ),
                  );
                },
              ),
            ),
        const SizedBox(height: 16),
        Text(
          strings.text('recentActivity'),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        for (final entry in history)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.history),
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
