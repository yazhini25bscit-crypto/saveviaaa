import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import 'application_guidance_screen.dart';
import 'scheme_comparison_screen.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.store.recordRecentlyViewed(widget.scheme);
      }
    });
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
                tooltip: strings.text('compareSchemes'),
                icon: const Icon(Icons.compare_arrows_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    buildSmoothRoute(
                      SchemeComparisonScreen(
                        store: widget.store,
                        initialSchemeA: scheme,
                      ),
                    ),
                  );
                },
              ),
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
                      strings.schemeTitle(scheme),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppPalette.crispWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.crispWhite.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppPalette.crispWhite,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${strings.text('verificationDate')}: ${scheme.verifiedDate}',
                            style: const TextStyle(
                              color: AppPalette.crispWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Readiness & Bookmark Stage Card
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

              // Scheme Benefits Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.card_giftcard_rounded,
                            color: AppPalette.civicGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.text('schemeBenefits'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppGradients.benefitPanel(theme.brightness),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          scheme.benefitHighlight,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppPalette.civicGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(scheme.overview, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      for (final benefit in scheme.benefits)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 17,
                                color: AppPalette.civicGreen,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(benefit)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                      _FactRow(label: strings.text('channel'), value: scheme.applicationMode),
                      _FactRow(label: strings.text('deadline'), value: scheme.deadlineInfo),
                      _FactRow(label: strings.text('helpline'), value: scheme.helpline),
                      _FactRow(label: strings.text('verificationDate'), value: scheme.verifiedDate),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Eligibility Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_user_rounded,
                            color: AppPalette.primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.text('eligibility'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final rule in scheme.eligibility)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.arrow_right_rounded,
                                size: 20,
                                color: AppPalette.primaryBlue,
                              ),
                              const SizedBox(width: 4),
                              Expanded(child: Text(rule)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Required Documents Checklist
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.text('requirements'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${widget.store.docProgressFor(scheme).done}/${widget.store.docProgressFor(scheme).total} ${strings.text('completedStatus')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppPalette.civicGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final doc in scheme.documents)
                _ChecklistTile(
                  checked: widget.store.isChecked(scheme.id, 'doc:${doc.id}'),
                  title: doc.label,
                  subtitle: '${doc.hint}\n${doc.example}',
                  statusLabel: widget.store.isChecked(scheme.id, 'doc:${doc.id}')
                      ? strings.text('completedStatus')
                      : strings.text('pendingStatus'),
                  onChanged: (_) => widget.store.toggleChecklist(
                    scheme,
                    'doc:${doc.id}',
                    doc.label,
                  ),
                ),
              const SizedBox(height: 12),

              // Application Steps Checklist + Dedicated Application Guidance Link
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      strings.text('applicationSteps'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        buildSmoothRoute(
                          ApplicationGuidanceScreen(
                            store: widget.store,
                            initialScheme: scheme,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.assistant_direction_rounded, size: 18),
                    label: Text(strings.text('applicationGuidance')),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < scheme.nextSteps.length; i++)
                _ChecklistTile(
                  checked: widget.store.isChecked(
                    scheme.id,
                    'step:${scheme.nextSteps[i].id}',
                  ),
                  title: '${strings.text('stepPrefix')} ${i + 1}: ${scheme.nextSteps[i].title}',
                  subtitle:
                      '${scheme.nextSteps[i].detail}\n${scheme.nextSteps[i].channel} • ${scheme.nextSteps[i].timeline}',
                  statusLabel: widget.store.isChecked(
                    scheme.id,
                    'step:${scheme.nextSteps[i].id}',
                  )
                      ? strings.text('completedStatus')
                      : strings.text('pendingStatus'),
                  onChanged: (_) => widget.store.toggleChecklist(
                    scheme,
                    'step:${scheme.nextSteps[i].id}',
                    scheme.nextSteps[i].title,
                  ),
                ),
              const SizedBox(height: 12),

              // Official Links Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.public_rounded,
                            color: AppPalette.primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.text('officialLinks'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final link in scheme.officialLinks)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGradients.benefitPanel(theme.brightness),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.link_rounded,
                                color: AppPalette.primaryBlue,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      link.label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      link.url,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: strings.text('copyLink'),
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 18,
                                  color: AppPalette.civicGreen,
                                ),
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: link.url));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${strings.text('linkCopied')}: ${link.url}',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Clear Citizen Examples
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
                        Text('${strings.text('profileLabel')}: ${ex.profile}'),
                        const SizedBox(height: 4),
                        Text('${strings.text('outcomeLabel')}: ${ex.outcome}'),
                        const SizedBox(height: 4),
                        Text(
                          '${strings.text('tipLabel')}: ${ex.takeaway}',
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

class _ChecklistTile extends StatelessWidget {
  final bool checked;
  final String title;
  final String subtitle;
  final String statusLabel;
  final ValueChanged<bool?> onChanged;

  const _ChecklistTile({
    required this.checked,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = checked
        ? AppPalette.mintTint.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
          )
        : (theme.cardTheme.color ?? theme.colorScheme.surface);
    final borderColor = checked
        ? AppPalette.civicGreen
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.7);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          activeColor: AppPalette.civicGreen,
          value: checked,
          onChanged: onChanged,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: checked
                      ? AppPalette.civicGreen
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          subtitle: Text(subtitle),
          isThreeLine: true,
        ),
      ),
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
            width: 115,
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
