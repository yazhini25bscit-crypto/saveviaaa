import 'package:material_ui/material_ui.dart';
import '../../models/scheme.dart';

class AppPalette {
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color deepBlue = Color(0xFF0D47A1);
  static const Color skyTint = Color(0xFFE8F2FF);
  static const Color civicGreen = Color(0xFF059669);
  static const Color mintGreen = Color(0xFF10B981);
  static const Color mintTint = Color(0xFFE7F8F2);
  static const Color crispWhite = Color(0xFFFFFFFF);
  static const Color softCanvas = Color(0xFFF3F7FC);
}

class AppGradients {
  static const LinearGradient heroBanner = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppPalette.deepBlue,
      AppPalette.primaryBlue,
      AppPalette.civicGreen,
    ],
  );

  static const LinearGradient actionButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppPalette.primaryBlue,
      AppPalette.civicGreen,
    ],
  );

  static LinearGradient benefitPanel(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppPalette.primaryBlue.withValues(alpha: 0.25),
          AppPalette.civicGreen.withValues(alpha: 0.22),
        ],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppPalette.skyTint,
        AppPalette.mintTint,
      ],
    );
  }
}

class AppIcons {
  static IconData forCategory(SchemeCategory category) {
    switch (category) {
      case SchemeCategory.education:
        return Icons.school_rounded;
      case SchemeCategory.healthcare:
        return Icons.health_and_safety_rounded;
      case SchemeCategory.agriculture:
        return Icons.agriculture_rounded;
      case SchemeCategory.housing:
        return Icons.home_work_rounded;
      case SchemeCategory.employment:
        return Icons.storefront_rounded;
      case SchemeCategory.welfare:
        return Icons.diversity_1_rounded;
    }
  }

  static IconData forStage(BookmarkStage stage) {
    switch (stage) {
      case BookmarkStage.saved:
        return Icons.bookmark_added_rounded;
      case BookmarkStage.preparing:
        return Icons.folder_copy_rounded;
      case BookmarkStage.ready:
        return Icons.verified_rounded;
      case BookmarkStage.submitted:
        return Icons.task_alt_rounded;
    }
  }
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primaryBlue,
      primary: AppPalette.primaryBlue,
      secondary: AppPalette.civicGreen,
      surface: AppPalette.crispWhite,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.softCanvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.crispWhite,
        foregroundColor: AppPalette.deepBlue,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppPalette.crispWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.crispWhite,
        indicatorColor: AppPalette.skyTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppPalette.primaryBlue);
          }
          return IconThemeData(color: scheme.onSurfaceVariant);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.crispWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppPalette.primaryBlue, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primaryBlue,
      primary: const Color(0xFF60A5FA),
      secondary: AppPalette.mintGreen,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0A1422),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF122033),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF122033),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

Route<T> buildSmoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
