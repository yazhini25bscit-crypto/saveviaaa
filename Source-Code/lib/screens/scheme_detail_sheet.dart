import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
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
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(scheme.shortCode),
            actions: [
              IconButton(
                tooltip: bookmark != null
                    ? strings.text('bookmarked')
                    : strings.text('bookmark'),
                icon: Icon(
                  bookmark != null
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: bookmark != null
                      ? AppPalette.civicGreen
                      : AppPalette.primaryBlue,
                ),
                onPressed: () => widget.store.toggleBookmark(scheme),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppGradients.heroBanner,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.forCategory(scheme.category),
                          color: AppPalette.crispWhite,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            scheme.ministry,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppPalette.crispWhite.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      scheme.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppPalette.crispWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress.ratio),
                        duration: const Duration(milliseconds: 350),
                        builder: (context, val, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${strings.text('readiness')}: ${progress.done}/${progress.total} (${(val * 100).round()}%)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: val,
                                minHeight: 8,
                                color: AppPalette.civicGreen,
                                backgroundColor:
                                    AppPalette.primaryBlue.withValues(alpha: 0.14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        strings.text('stageLabel'),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: BookmarkStage.values.map((stage) {
                          final selected = bookmark?.stage == stage;
                          return ChoiceChip(
                            avatar: Icon(
                              AppIcons.forStage(stage),
                              size: 16,
                              color: selected
                                  ? AppPalette.civicGreen
                                  : AppPalette.primaryBlue,
                            ),
                            label: Text(strings.stageLabelFor(stage)),
                            selected: selected,
                            selectedColor: AppPalette.mintTint,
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
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            color: AppPalette.primaryBlue,
                          ),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            widget.store.updateNote(scheme, _noteController.text);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(strings.text('saveNote'))),
                            );
                          },
                          icon: const Icon(Icons.save_rounded, size: 17),
                          label: Text(strings.text('saveNote')),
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
                      Text(scheme.overview, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 10),
                      _FactRow(label: strings.text('benefit'), value: scheme.benefitHighlight),
                      _FactRow(label: strings.text('channel'), value: scheme.applicationMode),
                      _FactRow(label: strings.text('deadline'), value: scheme.deadlineInfo),
                      _FactRow(label: strings.text('helpline'), value: scheme.helpline),
                      const SizedBox(height: 10),
                      Text(
                        strings.text('eligibility'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppPalette.primaryBlue,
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
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              for (final doc in scheme.documents)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: widget.store.isChecked(scheme.id, 'doc:${doc.id}')
                        ? AppPalette.mintTint.withValues(
                            alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
                          )
                        : (theme.cardTheme.color ?? theme.colorScheme.surface),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: widget.store.isChecked(scheme.id, 'doc:${doc.id}')
                          ? AppPalette.civicGreen
                          : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: CheckboxListTile(
                    activeColor: AppPalette.civicGreen,
                    value: widget.store.isChecked(scheme.id, 'doc:${doc.id}'),
                    onChanged: (_) => widget.store.toggleChecklist(
                      scheme,
                      'doc:${doc.id}',
                      doc.label,
                    ),
                    title: Text(
                      doc.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${doc.hint}\n${doc.example}'),
                    isThreeLine: true,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                strings.text('nextSteps'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < scheme.nextSteps.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: widget.store.isChecked(
                      scheme.id,
                      'step:${scheme.nextSteps[i].id}',
                    )
                        ? AppPalette.mintTint.withValues(
                            alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
                          )
                        : (theme.cardTheme.color ?? theme.colorScheme.surface),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: widget.store.isChecked(
                        scheme.id,
                        'step:${scheme.nextSteps[i].id}',
                      )
                          ? AppPalette.civicGreen
                          : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: CheckboxListTile(
                    activeColor: AppPalette.civicGreen,
                    value: widget.store.isChecked(
                      scheme.id,
                      'step:${scheme.nextSteps[i].id}',
                    ),
                    onChanged: (_) => widget.store.toggleChecklist(
                      scheme,
                      'step:${scheme.nextSteps[i].id}',
                      scheme.nextSteps[i].title,
                    ),
                    title: Text(
                      'Step ${i + 1}: ${scheme.nextSteps[i].title}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${scheme.nextSteps[i].detail}\n${scheme.nextSteps[i].channel} • ${scheme.nextSteps[i].timeline}',
                    ),
                    isThreeLine: true,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                strings.text('clearExamples'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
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
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppPalette.primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Profile: ${ex.profile}'),
                        const SizedBox(height: 4),
                        Text('Outcome: ${ex.outcome}'),
                        const SizedBox(height: 4),
                        Text(
                          'Tip: ${ex.takeaway}',
                          style: const TextStyle(
                            color: AppPalette.civicGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
