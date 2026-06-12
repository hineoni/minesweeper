import 'package:flutter/material.dart';

import '../../models/enums.dart';

class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.backgroundGradient,
    required this.panelGradient,
    required this.panelBorder,
    required this.glowColor,
    required this.gridLineColor,
    required this.closedCellStart,
    required this.closedCellEnd,
    required this.openCellColor,
    required this.flagColor,
    required this.mineColor,
  });

  final List<Color> backgroundGradient;
  final List<Color> panelGradient;
  final Color panelBorder;
  final Color glowColor;
  final Color gridLineColor;
  final Color closedCellStart;
  final Color closedCellEnd;
  final Color openCellColor;
  final Color flagColor;
  final Color mineColor;

  @override
  AppThemeTokens copyWith({
    List<Color>? backgroundGradient,
    List<Color>? panelGradient,
    Color? panelBorder,
    Color? glowColor,
    Color? gridLineColor,
    Color? closedCellStart,
    Color? closedCellEnd,
    Color? openCellColor,
    Color? flagColor,
    Color? mineColor,
  }) {
    return AppThemeTokens(
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      panelGradient: panelGradient ?? this.panelGradient,
      panelBorder: panelBorder ?? this.panelBorder,
      glowColor: glowColor ?? this.glowColor,
      gridLineColor: gridLineColor ?? this.gridLineColor,
      closedCellStart: closedCellStart ?? this.closedCellStart,
      closedCellEnd: closedCellEnd ?? this.closedCellEnd,
      openCellColor: openCellColor ?? this.openCellColor,
      flagColor: flagColor ?? this.flagColor,
      mineColor: mineColor ?? this.mineColor,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) {
      return this;
    }
    return AppThemeTokens(
      backgroundGradient: _lerpList(
        backgroundGradient,
        other.backgroundGradient,
        t,
      ),
      panelGradient: _lerpList(panelGradient, other.panelGradient, t),
      panelBorder: Color.lerp(panelBorder, other.panelBorder, t)!,
      glowColor: Color.lerp(glowColor, other.glowColor, t)!,
      gridLineColor: Color.lerp(gridLineColor, other.gridLineColor, t)!,
      closedCellStart: Color.lerp(closedCellStart, other.closedCellStart, t)!,
      closedCellEnd: Color.lerp(closedCellEnd, other.closedCellEnd, t)!,
      openCellColor: Color.lerp(openCellColor, other.openCellColor, t)!,
      flagColor: Color.lerp(flagColor, other.flagColor, t)!,
      mineColor: Color.lerp(mineColor, other.mineColor, t)!,
    );
  }

  static List<Color> _lerpList(List<Color> a, List<Color> b, double t) {
    return [for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!];
  }
}

class AppTheme {
  static ThemeData byType(AppThemeType type) {
    final colors = switch (type) {
      AppThemeType.light => const ColorScheme.light(
        primary: Color(0xFF0E7490),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFCFFAFE),
        onPrimaryContainer: Color(0xFF083344),
        secondary: Color(0xFF0D9488),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFCCFBF1),
        onSecondaryContainer: Color(0xFF042F2E),
        tertiary: Color(0xFFF97316),
        onTertiary: Color(0xFFFFFFFF),
        error: Color(0xFFE11D48),
        surface: Color(0xFFF8FBFF),
        onSurface: Color(0xFF10202B),
        surfaceContainerHighest: Color(0xFFE6F3F7),
        outline: Color(0xFF8AA8B3),
      ),
      AppThemeType.dark => const ColorScheme.dark(
        primary: Color(0xFF22D3EE),
        onPrimary: Color(0xFF06262D),
        primaryContainer: Color(0xFF164E63),
        onPrimaryContainer: Color(0xFFCFFAFE),
        secondary: Color(0xFF38BDF8),
        onSecondary: Color(0xFF082F49),
        secondaryContainer: Color(0xFF0C4A6E),
        onSecondaryContainer: Color(0xFFE0F2FE),
        tertiary: Color(0xFFFACC15),
        onTertiary: Color(0xFF2B2100),
        error: Color(0xFFFB7185),
        surface: Color(0xFF0B1118),
        onSurface: Color(0xFFE5F7FF),
        surfaceContainerHighest: Color(0xFF172532),
        outline: Color(0xFF426171),
      ),
      AppThemeType.purple => const ColorScheme.light(
        primary: Color(0xFF6D28D9),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFEDE9FE),
        onPrimaryContainer: Color(0xFF2E1065),
        secondary: Color(0xFF14B8A6),
        onSecondary: Color(0xFF002C27),
        secondaryContainer: Color(0xFFCCFBF1),
        onSecondaryContainer: Color(0xFF042F2E),
        tertiary: Color(0xFFEC4899),
        onTertiary: Color(0xFFFFFFFF),
        error: Color(0xFFDC2626),
        surface: Color(0xFFFBF7FF),
        onSurface: Color(0xFF241733),
        surfaceContainerHighest: Color(0xFFEDE3FF),
        outline: Color(0xFF9B8AB7),
      ),
    };
    final tokens = switch (type) {
      AppThemeType.light => const AppThemeTokens(
        backgroundGradient: [
          Color(0xFFF8FCFF),
          Color(0xFFEFF8FA),
          Color(0xFFF7F2FF),
        ],
        panelGradient: [Color(0xF2FFFFFF), Color(0xEAF0FAFF)],
        panelBorder: Color(0x66B5D8E2),
        glowColor: Color(0x3322D3EE),
        gridLineColor: Color(0x668AA8B3),
        closedCellStart: Color(0xFF0891B2),
        closedCellEnd: Color(0xFF2DD4BF),
        openCellColor: Color(0xFFEAF6FA),
        flagColor: Color(0xFFF97316),
        mineColor: Color(0xFFE11D48),
      ),
      AppThemeType.dark => const AppThemeTokens(
        backgroundGradient: [
          Color(0xFF070B10),
          Color(0xFF0B1720),
          Color(0xFF071A24),
        ],
        panelGradient: [Color(0xEE101B27), Color(0xE90B2632)],
        panelBorder: Color(0x6645D9F4),
        glowColor: Color(0x4022D3EE),
        gridLineColor: Color(0x80426171),
        closedCellStart: Color(0xFF155E75),
        closedCellEnd: Color(0xFF0891B2),
        openCellColor: Color(0xFF12212C),
        flagColor: Color(0xFFFACC15),
        mineColor: Color(0xFFFB7185),
      ),
      AppThemeType.purple => const AppThemeTokens(
        backgroundGradient: [
          Color(0xFFFFFBFF),
          Color(0xFFF2E8FF),
          Color(0xFFE7FFFB),
        ],
        panelGradient: [Color(0xF7FFFFFF), Color(0xEEEFE6FF)],
        panelBorder: Color(0x669B8AB7),
        glowColor: Color(0x337C3AED),
        gridLineColor: Color(0x669B8AB7),
        closedCellStart: Color(0xFF6D28D9),
        closedCellEnd: Color(0xFF14B8A6),
        openCellColor: Color(0xFFF1E9FF),
        flagColor: Color(0xFFEC4899),
        mineColor: Color(0xFFDC2626),
      ),
    };

    return ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colors.onSurface,
        titleTextStyle: TextStyle(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surface.withValues(alpha: 0.72),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.panelBorder),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.76),
        selectedColor: colors.primaryContainer,
        labelStyle: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: tokens.panelBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: tokens.panelBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface.withValues(alpha: 0.78),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.panelBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 1.6),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.primary;
            }
            return colors.surface.withValues(alpha: 0.54);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.onPrimary;
            }
            return colors.onSurface;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.onPrimary;
            }
            return colors.onSurface;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: tokens.panelBorder)),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: colors.surface.withValues(alpha: 0.88),
        indicatorColor: colors.primary.withValues(alpha: 0.18),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
      extensions: [tokens],
    );
  }
}
