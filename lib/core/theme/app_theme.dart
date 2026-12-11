import 'package:flutter/material.dart';

@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.page,
    required this.listCard,
    required this.textPrimary,
    required this.textSecondary,
    required this.lime,
    required this.up,
    required this.down,
    required this.buttonFill,
    required this.buttonLabel,
    required this.heroGradient,
    required this.pagePadding,
    required this.cardGap,
    required this.heroRadius,
    required this.listRadius,
    required this.buttonHeight,
    required this.pillHeight,
    required this.rowHeight,
  });

  final Color page;
  final Color listCard;
  final Color textPrimary;
  final Color textSecondary;
  final Color lime;
  final Color up;
  final Color down;
  final Color buttonFill;
  final Color buttonLabel;
  final LinearGradient heroGradient;
  final double pagePadding;
  final double cardGap;
  final double heroRadius;
  final double listRadius;
  final double buttonHeight;
  final double pillHeight;
  final double rowHeight;

  static const standard = AppTokens(
    page: Color(0xFF0E0D12),
    listCard: Color(0xFF1A1A22),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA39EAD),
    lime: Color(0xFFE4F57A),
    up: Color(0xFF3DDC97),
    down: Color(0xFFFF6B8A),
    buttonFill: Color(0xFFFFFFFF),
    buttonLabel: Color(0xFF111111),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF2C2144), Color(0xFF6A4A62)],
    ),
    pagePadding: 20,
    cardGap: 12,
    heroRadius: 28,
    listRadius: 22,
    buttonHeight: 56,
    pillHeight: 36,
    rowHeight: 72,
  );

  @override
  AppTokens copyWith({
    Color? page,
    Color? listCard,
    Color? textPrimary,
    Color? textSecondary,
    Color? lime,
    Color? up,
    Color? down,
    Color? buttonFill,
    Color? buttonLabel,
    LinearGradient? heroGradient,
    double? pagePadding,
    double? cardGap,
    double? heroRadius,
    double? listRadius,
    double? buttonHeight,
    double? pillHeight,
    double? rowHeight,
  }) {
    return AppTokens(
      page: page ?? this.page,
      listCard: listCard ?? this.listCard,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      lime: lime ?? this.lime,
      up: up ?? this.up,
      down: down ?? this.down,
      buttonFill: buttonFill ?? this.buttonFill,
      buttonLabel: buttonLabel ?? this.buttonLabel,
      heroGradient: heroGradient ?? this.heroGradient,
      pagePadding: pagePadding ?? this.pagePadding,
      cardGap: cardGap ?? this.cardGap,
      heroRadius: heroRadius ?? this.heroRadius,
      listRadius: listRadius ?? this.listRadius,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      pillHeight: pillHeight ?? this.pillHeight,
      rowHeight: rowHeight ?? this.rowHeight,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      page: Color.lerp(page, other.page, t)!,
      listCard: Color.lerp(listCard, other.listCard, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      up: Color.lerp(up, other.up, t)!,
      down: Color.lerp(down, other.down, t)!,
      buttonFill: Color.lerp(buttonFill, other.buttonFill, t)!,
      buttonLabel: Color.lerp(buttonLabel, other.buttonLabel, t)!,
      heroGradient: t < 0.5 ? heroGradient : other.heroGradient,
      pagePadding: pagePadding,
      cardGap: cardGap,
      heroRadius: heroRadius,
      listRadius: listRadius,
      buttonHeight: buttonHeight,
      pillHeight: pillHeight,
      rowHeight: rowHeight,
    );
  }
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

abstract final class AppTheme {
  static ThemeData dark() {
    const tokens = AppTokens.standard;
    final text = TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 40,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
        letterSpacing: -1,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
        letterSpacing: -0.4,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: tokens.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: tokens.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: tokens.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: tokens.buttonLabel,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: tokens.page,
      canvasColor: tokens.page,
      colorScheme: ColorScheme.dark(
        surface: tokens.page,
        primary: tokens.lime,
        onPrimary: tokens.buttonLabel,
        secondary: tokens.lime,
        onSurface: tokens.textPrimary,
      ),
      textTheme: text,
      extensions: const [tokens],
      splashFactory: NoSplash.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.page,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.listCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.heroRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.buttonFill,
        foregroundColor: tokens.buttonLabel,
        extendedTextStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.buttonHeight),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.listCard,
        contentTextStyle: text.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.listRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.page,
        hintStyle: text.bodyMedium?.copyWith(color: tokens.textSecondary),
        labelStyle: text.bodySmall,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.listRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.listRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.listRadius),
          borderSide: BorderSide(color: tokens.lime),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.textPrimary,
        selectionColor: tokens.lime.withValues(alpha: 0.35),
      ),
    );
  }
}
