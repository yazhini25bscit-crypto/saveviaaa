import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../state/eligibility_engine.dart';
import '../state/savevia_store.dart';
import 'scheme_detail_sheet.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  final SaveviaStore store;

  const EligibilityCheckerScreen({
    super.key,
    required this.store,
  });

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController(text: '21');
  final _incomeController = TextEditingController(text: '180000');
  CitizenOccupation _occupation = CitizenOccupation.student;
  String _selectedState = EligibilityEngine.states.first;
  List<EligibilityEvaluation>? _results;

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _runCheck() {
    if (!_formKey.currentState!.validate()) return;
    final profile = EligibilityProfile(
      age: int.parse(_ageController.text.trim()),
      annualIncome: int.parse(_incomeController.text.trim()),
      occupation: _occupation,
      state: _selectedState,
    );
    setState(() {
      _results = EligibilityEngine.evaluateAll(widget.store.schemes, profile);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final strings = AppStrings(widget.store.languageCode);
        final theme = Theme.of(context);
        final results = _results;
        final eligibleList =
            results?.where((r) => r.eligible).toList() ?? const [];
        final otherList =
            results?.where((r) => !r.eligible).toList() ?? const [];

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.text('eligibilityChecker')),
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppPalette.crispWhite.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: AppPalette.crispWhite,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('eligibilityChecker'),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppPalette.crispWhite,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.text('eligibilitySubtitle'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppPalette.crispWhite.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ageController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: strings.text('ageLabel'),
                                  prefixIcon: const Icon(Icons.cake_outlined),
                                ),
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 0 || n > 120) {
                                    return 'Enter age 0–120';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _incomeController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: strings.text('incomeLabel'),
                                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                                ),
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 0) {
                                    return 'Enter valid income';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<CitizenOccupation>(
                          initialValue: _occupation,
                          decoration: InputDecoration(
                            labelText: strings.text('occupationLabel'),
                            prefixIcon: const Icon(Icons.work_outline_rounded),
                          ),
                          items: CitizenOccupation.values
                              .map(
                                (occ) => DropdownMenuItem<CitizenOccupation>(
                                  value: occ,
                                  child: Text(strings.text('occ_${occ.name}')),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _occupation = val);
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedState,
                          decoration: InputDecoration(
                            labelText: strings.text('stateLabel'),
                            prefixIcon: const Icon(Icons.location_on_outlined),
                          ),
                          items: EligibilityEngine.states
                              .map(
                                (st) => DropdownMenuItem<String>(
                                  value: st,
                                  child: Text(st),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedState = val);
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppGradients.actionButton,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: FilledButton.icon(
                              onPressed: _runCheck,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: AppPalette.crispWhite,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(Icons.check_circle_outline_rounded),
                              label: Text(
                                strings.text('checkEligibility'),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (results != null) ...[
                const SizedBox(height: 18),
                Text(
                  '${strings.text('eligibleMatches')} (${eligibleList.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppPalette.civicGreen,
                  ),
                ),
                const SizedBox(height: 8),
                if (eligibleList.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text('No direct matches for this profile. Adjust inputs above to explore other schemes.'),
                    ),
                  )
                else
                  for (final match in eligibleList)
                    _EligibilityResultCard(
                      evaluation: match,
                      store: widget.store,
                      strings: strings,
                    ),
                if (otherList.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    '${strings.text('otherSchemes')} (${otherList.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final match in otherList)
                    _EligibilityResultCard(
                      evaluation: match,
                      store: widget.store,
                      strings: strings,
                    ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _EligibilityResultCard extends StatelessWidget {
  final EligibilityEvaluation evaluation;
  final SaveviaStore store;
  final AppStrings strings;

  const _EligibilityResultCard({
    required this.evaluation,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = evaluation.scheme;
    final bookmarked = store.isBookmarked(scheme.id);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: evaluation.eligible
              ? AppPalette.civicGreen
              : theme.colorScheme.outlineVariant,
          width: evaluation.eligible ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  evaluation.eligible
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  color: evaluation.eligible
                      ? AppPalette.civicGreen
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    scheme.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: bookmarked
                      ? strings.text('bookmarked')
                      : strings.text('bookmark'),
                  icon: Icon(
                    bookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    color: bookmarked
                        ? AppPalette.civicGreen
                        : AppPalette.primaryBlue,
                  ),
                  onPressed: () => store.toggleBookmark(scheme),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              evaluation.reason,
              style: theme.textTheme.bodySmall?.copyWith(
                color: evaluation.eligible
                    ? AppPalette.civicGreen
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: evaluation.eligible ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).push(
                    buildSmoothRoute(
                      SchemeDetailScreen(scheme: scheme, store: store),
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
    );
  }
}
