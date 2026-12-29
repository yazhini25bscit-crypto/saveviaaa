import 'package:material_ui/material_ui.dart';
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
          Text(
            '${strings.stageLabelFor(stage)} (${store.schemesInStage(stage).length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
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
          const SizedBox(height: 14),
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
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          scheme.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            '${strings.text('readiness')}: ${progress.done}/${progress.total}',
            if (bookmark != null && bookmark.note.isNotEmpty) bookmark.note,
          ].join('\n'),
        ),
        isThreeLine: bookmark != null && bookmark.note.isNotEmpty,
        trailing: FilledButton.tonal(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SchemeDetailScreen(
                  scheme: scheme,
                  store: store,
                ),
              ),
            );
          },
          child: Text(strings.text('openGuide')),
        ),
      ),
    );
  }
}
