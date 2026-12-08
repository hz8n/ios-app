import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData dark({bool highContrast = false}) =>
      _build(brightness: Brightness.dark, highContrast: highContrast);

  static ThemeData light({bool highContrast = false}) =>
      _build(brightness: Brightness.light, highContrast: highContrast);

  static ThemeData _build({
    required Brightness brightness,
    required bool highContrast,
  }) {
    final isDark = brightness == Brightness.dark;
    final textColor = isDark ? AppColors.text : AppColors.lightText;
    final mutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final surfaceColor = isDark
        ? AppColors.background
        : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.card : AppColors.lightCard;
    final outlineColor = isDark
        ? (highContrast ? AppColors.primaryBright : AppColors.outline)
        : (highContrast ? AppColors.primaryDeep : AppColors.lightOutline);

    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    );

    final scheme = baseScheme.copyWith(
      primary: isDark ? AppColors.primary : AppColors.primaryDeep,
      onPrimary: Colors.white,
      primaryContainer: isDark
          ? AppColors.primaryWash
          : const Color(0xFFEDE3FF),
      onPrimaryContainer: isDark
          ? AppColors.primaryBright
          : AppColors.primaryDeep,
      secondary: isDark ? AppColors.cyan : AppColors.cyanDeep,
      onSecondary: isDark ? AppColors.background : Colors.white,
      secondaryContainer: isDark
          ? const Color(0xFF0B2B33)
          : const Color(0xFFD9F7FC),
      onSecondaryContainer: isDark ? AppColors.cyan : const Color(0xFF075E6B),
      tertiary: AppColors.pink,
      onTertiary: Colors.white,
      error: AppColors.rose,
      onError: Colors.white,
      surface: surfaceColor,
      onSurface: textColor,
      surfaceContainerLowest: isDark ? AppColors.background : Colors.white,
      surfaceContainerLow: isDark
          ? AppColors.backgroundSoft
          : const Color(0xFFF2EDFA),
      surfaceContainer: isDark ? AppColors.surface : const Color(0xFFEDE7F7),
      surfaceContainerHigh: cardColor,
      surfaceContainerHighest: isDark
          ? AppColors.cardSoft
          : const Color(0xFFE7DFF4),
      onSurfaceVariant: mutedColor,
      outline: outlineColor,
      outlineVariant: isDark ? AppColors.outlineSoft : const Color(0xFFEFE9F7),
      shadow: Colors.black,
    );

    final baseText = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseText
        .apply(
          fontFamily: 'Cairo',
          fontFamilyFallback: const ['SpaceGrotesk'],
          bodyColor: textColor,
          displayColor: textColor,
        )
        .copyWith(
          displayLarge: _style(
            baseText.displayLarge,
            textColor,
            FontWeight.w800,
            -1.4,
          ),
          displayMedium: _style(
            baseText.displayMedium,
            textColor,
            FontWeight.w800,
            -1.0,
          ),
          displaySmall: _style(
            baseText.displaySmall,
            textColor,
            FontWeight.w700,
            -0.6,
          ),
          headlineLarge: _style(
            baseText.headlineLarge,
            textColor,
            FontWeight.w800,
            -0.4,
          ),
          headlineMedium: _style(
            baseText.headlineMedium,
            textColor,
            FontWeight.w700,
            -0.3,
          ),
          headlineSmall: _style(
            baseText.headlineSmall,
            textColor,
            FontWeight.w700,
            -0.2,
          ),
          titleLarge: _style(
            baseText.titleLarge,
            textColor,
            FontWeight.w700,
            0,
          ),
          titleMedium: _style(
            baseText.titleMedium,
            textColor,
            FontWeight.w600,
            0,
          ),
          titleSmall: _style(
            baseText.titleSmall,
            textColor,
            FontWeight.w600,
            0,
          ),
          bodyLarge: _style(
            baseText.bodyLarge,
            textColor,
            FontWeight.w400,
            0.2,
          ),
          bodyMedium: _style(
            baseText.bodyMedium,
            textColor,
            FontWeight.w400,
            0.3,
          ),
          bodySmall: _style(
            baseText.bodySmall,
            mutedColor,
            FontWeight.w400,
            0.35,
          ),
          labelLarge: _style(
            baseText.labelLarge,
            textColor,
            FontWeight.w600,
            0.2,
          ),
          labelMedium: _style(
            baseText.labelMedium,
            mutedColor,
            FontWeight.w600,
            0.3,
          ),
          labelSmall: _style(
            baseText.labelSmall,
            mutedColor,
            FontWeight.w500,
            0.35,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceColor,
      canvasColor: surfaceColor,
      fontFamily: 'Cairo',
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: outlineColor.withValues(alpha: highContrast ? 0.8 : 0.45),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineColor.withValues(alpha: 0.55),
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: outlineColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark
              ? AppColors.primaryBright
              : AppColors.primaryDeep,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textColor,
          minimumSize: const Size(40, 40),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? AppColors.card.withValues(alpha: 0.85)
            : Colors.white,
        hintStyle: textTheme.bodyMedium?.copyWith(color: mutedColor),
        labelStyle: textTheme.bodyMedium?.copyWith(color: mutedColor),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.primaryBright : AppColors.primaryDeep,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: _border(outlineColor),
        enabledBorder: _border(outlineColor),
        focusedBorder: _border(
          isDark ? AppColors.primary : AppColors.primaryDeep,
          width: 1.4,
        ),
        errorBorder: _border(AppColors.rose),
        focusedErrorBorder: _border(AppColors.rose, width: 1.4),
        prefixIconColor: mutedColor,
        suffixIconColor: mutedColor,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.card : const Color(0xFFF1EAFA),
        selectedColor: isDark ? AppColors.primaryWash : const Color(0xFFE3D5FF),
        disabledColor: cardColor,
        labelStyle: textTheme.labelMedium!,
        secondaryLabelStyle: textTheme.labelMedium!,
        side: BorderSide(color: outlineColor.withValues(alpha: 0.55)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        showCheckmark: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppColors.cardRaised : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: outlineColor.withValues(alpha: 0.7)),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? AppColors.cardRaised : Colors.white,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: isDark ? AppColors.cardRaised : Colors.white,
        modalBarrierColor: Colors.black.withValues(alpha: 0.7),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.cardSoft : const Color(0xFF231B35),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.all(16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : mutedColor,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : (isDark ? AppColors.cardSoft : const Color(0xFFDDD4EC)),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: isDark
            ? AppColors.cardSoft
            : const Color(0xFFE6DDF4),
        thumbColor: Colors.white,
        overlayColor: AppColors.primary.withValues(alpha: 0.15),
        trackHeight: 5,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primaryWash,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardSoft : const Color(0xFF231B35),
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: textTheme.labelMedium?.copyWith(color: Colors.white),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          isDark
              ? AppColors.primary.withValues(alpha: 0.45)
              : AppColors.primaryDeep.withValues(alpha: 0.35),
        ),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(5),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextStyle? _style(
    TextStyle? base,
    Color color,
    FontWeight weight,
    double letterSpacing,
  ) {
    return base?.copyWith(
      color: color,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: 1.32,
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color.withValues(alpha: 0.7), width: width),
    );
  }
}
