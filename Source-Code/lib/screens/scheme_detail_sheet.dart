import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';

class SchemeDetailScreen extends StatefulWidget {
  final GovernmentScheme scheme;
  final SaveviaStore store;

  const SchemeDetailScreen({
    super.key,
    required this.scheme,
    required this.store,
  });

  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(
      text: widget.store.bookmarkFor(widget.scheme.id)?.note ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final strings = AppStrings(widget.store.languageCode);
        final scheme = widget.scheme;
        final bookmark = widget.store.bookmarkFor(scheme.id);
        final progress = widget.store.progressFor(scheme);

        return Scaffold(
          appBar: AppBar(
            title: Text(scheme.shortCode),
            actions: [
              IconButton(
                tooltip: bookmark != null
                    ? strings.text('bookmarked')
                    : strings.text('bookmark'),
                icon: Icon(
                  bookmark != null ? Icons.bookmark : Icons.bookmark_border,
                ),
                onPressed: () => widget.store.toggleBookmark(scheme),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                scheme.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                scheme.ministry,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${strings.text('readiness')}: ${progress.done}/${progress.total} (${(progress.ratio * 100).round()}%)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: progress.ratio),
                      const SizedBox(height: 12),
                      Text(
                        strings.text('stageLabel'),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: BookmarkStage.values.map((stage) {
                          final selected = bookmark?.stage == stage;
                          return ChoiceChip(
                            label: Text(strings.stageLabelFor(stage)),
                            selected: selected,
                            onSelected: (_) =>
                                widget.store.updateStage(scheme, stage),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _noteController,
                        decoration: InputDecoration(
                          labelText: strings.text('noteLabel'),
                          hintText: strings.text('noteHint'),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonal(
                          onPressed: () {
                            widget.store.updateNote(scheme, _noteController.text);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(strings.text('saveNote'))),
                            );
                          },
                          child: Text(strings.text('saveNote')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scheme.overview,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      _FactRow(label: strings.text('benefit'), value: scheme.benefitHighlight),
                      _FactRow(label: strings.text('channel'), value: scheme.applicationMode),
                      _FactRow(label: strings.text('deadline'), value: scheme.deadlineInfo),
                      _FactRow(label: strings.text('helpline'), value: scheme.helpline),
                      const SizedBox(height: 10),
                      Text(
                        strings.text('eligibility'),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      for (final rule in scheme.eligibility)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text('• $rule'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                strings.text('requirements'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              for (final doc in scheme.documents)
                Card(
                  child: CheckboxListTile(
                    value: widget.store.isChecked(scheme.id, 'doc:${doc.id}'),
                    onChanged: (_) => widget.store.toggleChecklist(
                      scheme,
                      'doc:${doc.id}',
                      doc.label,
                    ),
                    title: Text(doc.label),
                    subtitle: Text('${doc.hint}\n${doc.example}'),
                    isThreeLine: true,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                strings.text('nextSteps'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < scheme.nextSteps.length; i++)
                Card(
                  child: CheckboxListTile(
                    value: widget.store.isChecked(
                      scheme.id,
                      'step:${scheme.nextSteps[i].id}',
                    ),
                    onChanged: (_) => widget.store.toggleChecklist(
                      scheme,
                      'step:${scheme.nextSteps[i].id}',
                      scheme.nextSteps[i].title,
                    ),
                    title: Text('Step ${i + 1}: ${scheme.nextSteps[i].title}'),
                    subtitle: Text(
                      '${scheme.nextSteps[i].detail}\n${scheme.nextSteps[i].channel} • ${scheme.nextSteps[i].timeline}',
                    ),
                    isThreeLine: true,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                strings.text('clearExamples'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              for (final ex in scheme.examples)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text('Profile: ${ex.profile}'),
                        const SizedBox(height: 4),
                        Text('Outcome: ${ex.outcome}'),
                        const SizedBox(height: 4),
                        Text('Tip: ${ex.takeaway}'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;

  const _FactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
