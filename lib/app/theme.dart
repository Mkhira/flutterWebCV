import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design_tokens.dart';

/// Builds the dark/light [ThemeData] for the app. Colors come from
/// [CvPalette] (ported from the HTML CSS variables); fonts come from
/// Google Fonts so we exactly match the HTML's Instrument Serif / Inter
/// Tight / JetBrains Mono stack.
class CvThemes {
  const CvThemes._();

  static ThemeData dark() => _build(palette: CvPalette.dark, brightness: Brightness.dark);
  static ThemeData light() => _build(palette: CvPalette.light, brightness: Brightness.light);

  static ThemeData _build({
    required CvPalette palette,
    required Brightness brightness,
  }) {
    // On-accent / on-error foreground is always palette.bg — tinted toward the
    // brand hue, AA-passing on both themes, no pure black/white anywhere.
    final onAccent = palette.bg;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: onAccent,
      secondary: palette.accent2,
      onSecondary: onAccent,
      error: palette.signal,
      onError: onAccent,
      surface: palette.bg,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.bg2,
      outline: palette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bg,
      canvasColor: palette.bg,
      dividerColor: palette.border,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: [palette],
    );

    // Body text uses Inter Tight. Display titles will opt into Instrument
    // Serif italics on demand via CvText helpers below; we don't force the
    // whole textTheme to serif because most copy is sans.
    final sansTextTheme = GoogleFonts.interTightTextTheme(base.textTheme).apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return base.copyWith(
      textTheme: sansTextTheme,
      primaryTextTheme: sansTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.navBg,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      iconTheme: IconThemeData(color: palette.ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: onAccent,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          textStyle: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.18 * 12,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.border),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: palette.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.pillBg,
        hintStyle: TextStyle(color: palette.inkFaint),
        labelStyle: TextStyle(color: palette.inkDim),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CvRadii.md),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CvRadii.md),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CvRadii.md),
          borderSide: BorderSide(color: palette.accent),
        ),
      ),
    );
  }
}

/// Typography helpers that compose Google Fonts on top of the active palette.
class CvText {
  const CvText._();

  /// Inter Tight (the body / UI sans).
  static TextStyle sans(BuildContext context, {double size = 16, FontWeight weight = FontWeight.w400, double? letterSpacing, Color? color}) {
    return GoogleFonts.interTight(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.ink,
    );
  }

  /// Instrument Serif — used for the italic accent words in HTML headings.
  static TextStyle display(BuildContext context, {double size = 48, FontStyle style = FontStyle.italic, Color? color, FontWeight weight = FontWeight.w400}) {
    return GoogleFonts.instrumentSerif(
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      color: color ?? context.palette.ink,
    );
  }

  /// JetBrains Mono — the eyebrow / section-number style from the HTML.
  static TextStyle mono(BuildContext context, {double size = 11, FontWeight weight = FontWeight.w500, double letterSpacing = 0.18 * 11, Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.inkFaint,
    );
  }
}
