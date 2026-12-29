import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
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
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppGradients.heroBanner,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: AppPalette.crispWhite,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  strings.text('clearExamples'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppPalette.crispWhite,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final scheme in schemes)
          if (scheme.examples.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final ex in scheme.examples)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: AppGradients.benefitPanel(theme.brightness),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text('• ${ex.profile}'),
                            Text('• ${ex.outcome}'),
                            Text('• ${ex.takeaway}'),
                          ],
                        ),
                      ),
                    if (scheme.documents.isNotEmpty)
                      Row(
                        children: [
                          const Icon(
                            Icons.description_rounded,
                            size: 16,
                            color: AppPalette.civicGreen,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              scheme.documents.first.example,
                              style: const TextStyle(
                                color: AppPalette.civicGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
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
                        icon: const Icon(Icons.checklist_rounded, size: 17),
                        label: Text(strings.text('openGuide')),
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
