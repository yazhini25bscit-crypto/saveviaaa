import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';

class OnboardingScreen extends StatefulWidget {
  final AppStrings strings;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.strings,
    required this.onLanguageChanged,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_currentPage < 2) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final theme = Theme.of(context);

    final slides = [
      _OnboardingSlideData(
        icon: Icons.search_rounded,
        secondaryIcon: Icons.category_rounded,
        badge: '01 • Scheme Search',
        title: strings.text('onb1Title'),
        body: strings.text('onb1Body'),
        highlights: const [
          'Instant keyword & document search',
          'Filter by Education, Health, Farming & Housing',
        ],
      ),
      _OnboardingSlideData(
        icon: Icons.bookmark_added_rounded,
        secondaryIcon: Icons.verified_user_rounded,
        badge: '02 • Bookmark & Eligibility',
        title: strings.text('onb2Title'),
        body: strings.text('onb2Body'),
        highlights: const [
          'Organize bookmarks into Saved, Preparing & Ready',
          'Clear eligibility rules with real citizen examples',
        ],
      ),
      _OnboardingSlideData(
        icon: Icons.checklist_rounded,
        secondaryIcon: Icons.task_alt_rounded,
        badge: '03 • Document Checklist',
        title: strings.text('onb3Title'),
        body: strings.text('onb3Body'),
        highlights: const [
          'Interactive document checklist with sample formats',
          'Step-by-step next actions & progress tracking',
        ],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PopupMenuButton<String>(
                    tooltip: 'Language',
                    onSelected: widget.onLanguageChanged,
                    itemBuilder: (_) => AppStrings.languageNames.entries
                        .map(
                          (e) => PopupMenuItem<String>(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    child: Chip(
                      avatar: const Icon(
                        Icons.translate_rounded,
                        size: 16,
                        color: AppPalette.primaryBlue,
                      ),
                      label: Text(
                        AppStrings.languageNames[strings.languageCode] ?? 'English',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: Text(
                      strings.text('skip'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 34,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGradients.heroBanner,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: AppPalette.primaryBlue.withValues(alpha: 0.24),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.crispWhite.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  slide.badge,
                                  style: const TextStyle(
                                    color: AppPalette.crispWhite,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    width: 96,
                                    height: 96,
                                    decoration: BoxDecoration(
                                      color: AppPalette.crispWhite,
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                    child: Icon(
                                      slide.icon,
                                      size: 48,
                                      color: AppPalette.primaryBlue,
                                    ),
                                  ),
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppPalette.civicGreen,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppPalette.crispWhite,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: Icon(
                                      slide.secondaryIcon,
                                      size: 18,
                                      color: AppPalette.crispWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),
                        for (final item in slide.highlights)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppGradients.benefitPanel(theme.brightness),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 18,
                                  color: AppPalette.civicGreen,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(slides.length, (idx) {
                      final active = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 26 : 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: active
                              ? AppPalette.civicGreen
                              : AppPalette.primaryBlue.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppGradients.actionButton,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: FilledButton.icon(
                      onPressed: _handleNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: AppPalette.crispWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      icon: Icon(
                        _currentPage == 2
                            ? Icons.rocket_launch_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _currentPage == 2
                            ? strings.text('getStarted')
                            : strings.text('next'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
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

class _OnboardingSlideData {
  final IconData icon;
  final IconData secondaryIcon;
  final String badge;
  final String title;
  final String body;
  final List<String> highlights;

  const _OnboardingSlideData({
    required this.icon,
    required this.secondaryIcon,
    required this.badge,
    required this.title,
    required this.body,
    required this.highlights,
  });
}
