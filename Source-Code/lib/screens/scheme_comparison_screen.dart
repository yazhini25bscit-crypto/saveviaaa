import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import 'scheme_detail_sheet.dart';

class SchemeComparisonScreen extends StatefulWidget {
  final SaveviaStore store;
  final GovernmentScheme? initialSchemeA;
  final GovernmentScheme? initialSchemeB;

  const SchemeComparisonScreen({
    super.key,
    required this.store,
    this.initialSchemeA,
    this.initialSchemeB,
  });

  @override
  State<SchemeComparisonScreen> createState() => _SchemeComparisonScreenState();
}

class _SchemeComparisonScreenState extends State<SchemeComparisonScreen> {
  late GovernmentScheme _schemeA;
  late GovernmentScheme _schemeB;

  @override
  void initState() {
    super.initState();
    final all = widget.store.schemes;
    _schemeA = widget.initialSchemeA ?? all.first;
    _schemeB = widget.initialSchemeB ??
        all.firstWhere(
          (s) => s.id != _schemeA.id,
          orElse: () => all.first,
        );
  }

  void _swap() {
    setState(() {
      final tmp = _schemeA;
      _schemeA = _schemeB;
      _schemeB = tmp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final strings = AppStrings(widget.store.languageCode);
        final theme = Theme.of(context);
        final schemes = widget.store.schemes;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.text('compareSchemes')),
            actions: [
              IconButton(
                tooltip: strings.text('swapSchemes'),
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: _swap,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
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
                        Icons.compare_arrows_rounded,
                        color: AppPalette.crispWhite,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('compareSchemes'),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppPalette.crispWhite,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            strings.text('compareSubtitle'),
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

              // Scheme A and Scheme B Selectors
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _schemeA.id,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: strings.text('schemeALabel'),
                          prefixIcon: const Icon(
                            Icons.looks_one_rounded,
                            color: AppPalette.primaryBlue,
                          ),
                        ),
                        items: schemes
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s.id,
                                child: Text(
                                  strings.schemeTitle(s),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          setState(() {
                            _schemeA = schemes.firstWhere((s) => s.id == id);
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: _schemeB.id,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: strings.text('schemeBLabel'),
                          prefixIcon: const Icon(
                            Icons.looks_two_rounded,
                            color: AppPalette.civicGreen,
                          ),
                        ),
                        items: schemes
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s.id,
                                child: Text(
                                  strings.schemeTitle(s),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          setState(() {
                            _schemeB = schemes.firstWhere((s) => s.id == id);
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 1. Benefits Comparison
              _ComparisonSectionCard(
                icon: Icons.card_giftcard_rounded,
                title: strings.text('schemeBenefits'),
                leftHeader: _schemeA.shortCode,
                rightHeader: _schemeB.shortCode,
                leftItems: [
                  _schemeA.benefitHighlight,
                  ..._schemeA.benefits,
                ],
                rightItems: [
                  _schemeB.benefitHighlight,
                  ..._schemeB.benefits,
                ],
              ),

              // 2. Eligibility Comparison
              _ComparisonSectionCard(
                icon: Icons.verified_user_rounded,
                title: strings.text('eligibility'),
                leftHeader: _schemeA.shortCode,
                rightHeader: _schemeB.shortCode,
                leftItems: _schemeA.eligibility,
                rightItems: _schemeB.eligibility,
              ),

              // 3. Required Documents Comparison
              _ComparisonSectionCard(
                icon: Icons.description_rounded,
                title: strings.text('requirements'),
                leftHeader:
                    '${_schemeA.shortCode} (${_schemeA.documents.length} ${strings.text('docsCountLabel')})',
                rightHeader:
                    '${_schemeB.shortCode} (${_schemeB.documents.length} ${strings.text('docsCountLabel')})',
                leftItems: _schemeA.documents.map((d) => d.label).toList(),
                rightItems: _schemeB.documents.map((d) => d.label).toList(),
              ),

              // 4. Application Process Comparison
              _ComparisonSectionCard(
                icon: Icons.route_rounded,
                title: strings.text('applicationProcess'),
                leftHeader:
                    '${_schemeA.shortCode} (${_schemeA.nextSteps.length} ${strings.text('stepsCountLabel')})',
                rightHeader:
                    '${_schemeB.shortCode} (${_schemeB.nextSteps.length} ${strings.text('stepsCountLabel')})',
                leftItems: [
                  '${strings.text('channel')}: ${_schemeA.applicationMode}',
                  '${strings.text('deadline')}: ${_schemeA.deadlineInfo}',
                  for (var i = 0; i < _schemeA.nextSteps.length; i++)
                    '${strings.text('stepPrefix')} ${i + 1}: ${_schemeA.nextSteps[i].title}',
                ],
                rightItems: [
                  '${strings.text('channel')}: ${_schemeB.applicationMode}',
                  '${strings.text('deadline')}: ${_schemeB.deadlineInfo}',
                  for (var i = 0; i < _schemeB.nextSteps.length; i++)
                    '${strings.text('stepPrefix')} ${i + 1}: ${_schemeB.nextSteps[i].title}',
                ],
              ),

              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).push(
                          buildSmoothRoute(
                            SchemeDetailScreen(
                              scheme: _schemeA,
                              store: widget.store,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: Text(_schemeA.shortCode),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).push(
                          buildSmoothRoute(
                            SchemeDetailScreen(
                              scheme: _schemeB,
                              store: widget.store,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: Text(_schemeB.shortCode),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ComparisonSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String leftHeader;
  final String rightHeader;
  final List<String> leftItems;
  final List<String> rightItems;

  const _ComparisonSectionCard({
    required this.icon,
    required this.title,
    required this.leftHeader,
    required this.rightHeader,
    required this.leftItems,
    required this.rightItems,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppPalette.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ComparisonColumn(
                      header: leftHeader,
                      accent: AppPalette.primaryBlue,
                      items: leftItems,
                    ),
                  ),
                  VerticalDivider(
                    width: 18,
                    thickness: 1,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  Expanded(
                    child: _ComparisonColumn(
                      header: rightHeader,
                      accent: AppPalette.civicGreen,
                      items: rightItems,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonColumn extends StatelessWidget {
  final String header;
  final Color accent;
  final List<String> items;

  const _ComparisonColumn({
    required this.header,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            header,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              '• $item',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
            ),
          ),
      ],
    );
  }
}
