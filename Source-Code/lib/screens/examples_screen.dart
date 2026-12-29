import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../state/savevia_store.dart';
import 'scheme_detail_sheet.dart';

class ExamplesScreen extends StatelessWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const ExamplesScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final schemes = store.schemes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          strings.text('clearExamples'),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        for (final scheme in schemes)
          if (scheme.examples.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheme.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    for (final ex in scheme.examples) ...[
                      Text(
                        ex.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text('• ${ex.profile}'),
                      Text('• ${ex.outcome}'),
                      Text('• ${ex.takeaway}'),
                      const SizedBox(height: 6),
                    ],
                    if (scheme.documents.isNotEmpty)
                      Text(
                        scheme.documents.first.example,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonal(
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
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
