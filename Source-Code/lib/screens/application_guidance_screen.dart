import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';

class ApplicationGuidanceScreen extends StatefulWidget {
  final SaveviaStore store;
  final GovernmentScheme? initialScheme;

  const ApplicationGuidanceScreen({
    super.key,
    required this.store,
    this.initialScheme,
  });

  @override
  State<ApplicationGuidanceScreen> createState() =>
      _ApplicationGuidanceScreenState();
}

class _ApplicationGuidanceScreenState extends State<ApplicationGuidanceScreen> {
  late GovernmentScheme _selectedScheme;

  @override
  void initState() {
    super.initState();
    _selectedScheme = widget.initialScheme ?? widget.store.schemes.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.store.recordRecentlyViewed(_selectedScheme);
      }
    });
  }

  void _copyPortalUrl(BuildContext context, AppStrings strings, String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${strings.text('linkCopied')}: $url')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final strings = AppStrings(widget.store.languageCode);
        final theme = Theme.of(context);
        final scheme = _selectedScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.text('applicationGuidance')),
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
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppPalette.crispWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.assistant_direction_rounded,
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
                                strings.text('applicationGuidance'),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: AppPalette.crispWhite,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                strings.text('guidanceSubtitle'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppPalette.crispWhite.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Scheme Selector
              DropdownButtonFormField<String>(
                initialValue: scheme.id,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: strings.text('allSchemes'),
                  prefixIcon: const Icon(
                    Icons.account_balance_rounded,
                    color: AppPalette.primaryBlue,
                  ),
                ),
                items: widget.store.schemes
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
                  final found = widget.store.schemes.firstWhere((s) => s.id == id);
                  widget.store.recordRecentlyViewed(found);
                  setState(() => _selectedScheme = found);
                },
              ),
              const SizedBox(height: 14),

              // Official Government Portals Card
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
                            strings.text('officialPortals'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${strings.text('channel')}: ${scheme.applicationMode} • ${strings.text('helpline')}: ${scheme.helpline}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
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
                                Icons.verified_rounded,
                                color: AppPalette.civicGreen,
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
                                  color: AppPalette.primaryBlue,
                                ),
                                onPressed: () =>
                                    _copyPortalUrl(context, strings, link.url),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Numbered Step-by-Step Instructions
              Text(
                strings.text('applicationSteps'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < scheme.nextSteps.length; i++)
                _GuidanceStepCard(
                  stepNumber: i + 1,
                  step: scheme.nextSteps[i],
                  fallbackPortal: scheme.officialLinks.isNotEmpty
                      ? scheme.officialLinks.first.url
                      : null,
                  checked: widget.store.isChecked(
                    scheme.id,
                    'step:${scheme.nextSteps[i].id}',
                  ),
                  strings: strings,
                  onToggle: () => widget.store.toggleChecklist(
                    scheme,
                    'step:${scheme.nextSteps[i].id}',
                    scheme.nextSteps[i].title,
                  ),
                  onCopyUrl: (url) => _copyPortalUrl(context, strings, url),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _GuidanceStepCard extends StatelessWidget {
  final int stepNumber;
  final SchemeStep step;
  final String? fallbackPortal;
  final bool checked;
  final AppStrings strings;
  final VoidCallback onToggle;
  final ValueChanged<String> onCopyUrl;

  const _GuidanceStepCard({
    required this.stepNumber,
    required this.step,
    required this.fallbackPortal,
    required this.checked,
    required this.strings,
    required this.onToggle,
    required this.onCopyUrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = step.portalUrl ?? fallbackPortal;
    final bgColor = checked
        ? AppPalette.mintTint.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.2 : 1,
          )
        : (theme.cardTheme.color ?? theme.colorScheme.surface);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: checked
                ? AppPalette.civicGreen
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.actionButton,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$stepNumber',
                      style: const TextStyle(
                        color: AppPalette.crispWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${step.channel} • ${step.timeline}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppPalette.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Checkbox(
                    activeColor: AppPalette.civicGreen,
                    value: checked,
                    onChanged: (_) => onToggle(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(step.detail, style: theme.textTheme.bodyMedium),
              if (url != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.link_rounded,
                      size: 16,
                      color: AppPalette.civicGreen,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        url,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => onCopyUrl(url),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(strings.text('copyLink')),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
