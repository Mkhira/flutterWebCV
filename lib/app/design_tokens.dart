import 'package:flutter/material.dart';

/// Palette ported verbatim from docs/cvWeb.html (`:root` + `[data-theme="light"]`,
/// lines 16-95). Exposed as a [ThemeExtension] so widgets read tokens via
/// `Theme.of(context).extension<CvPalette>()` without depending on
/// MaterialColorScheme semantics that don't map 1:1 to the HTML design.
@immutable
class CvPalette extends ThemeExtension<CvPalette> {
  // Backgrounds
  final Color bg;
  final Color bg2;
  final Color bg3;

  // Borders
  final Color border;
  final Color borderHi;

  // Ink (foreground)
  final Color ink;
  final Color inkDim;
  final Color inkFaint;

  // Accent
  final Color accent;
  final Color accent2;
  final Color accentGlow;
  final Color accentSoft;
  final Color accentFaint;
  final Color accentTagBg;
  final Color accentTagBorder;

  // Signal (warm warning / highlight)
  final Color signal;
  final Color signalSoft;
  final Color signalBorder;
  final Color signalStrong;
  // Text color for mono labels sitting on [signalSoft] surfaces. Dark theme
  // reuses [signal] (warm coral on deep navy passes AA easily). Light theme
  // uses a darker brick so AA-contrast is preserved on the very-light wash.
  final Color signalInk;

  // Misc surfaces
  final Color navBg;
  final Color modalOverlay;
  final Color pillBg;
  final Color inverse;
  final Color inverseInk;
  final Color canvasDot;
  final Color canvasLine;

  // Glass
  final Color glass;
  final Color glassHi;
  final Color glassLight;

  const CvPalette({
    required this.bg,
    required this.bg2,
    required this.bg3,
    required this.border,
    required this.borderHi,
    required this.ink,
    required this.inkDim,
    required this.inkFaint,
    required this.accent,
    required this.accent2,
    required this.accentGlow,
    required this.accentSoft,
    required this.accentFaint,
    required this.accentTagBg,
    required this.accentTagBorder,
    required this.signal,
    required this.signalSoft,
    required this.signalBorder,
    required this.signalStrong,
    required this.signalInk,
    required this.navBg,
    required this.modalOverlay,
    required this.pillBg,
    required this.inverse,
    required this.inverseInk,
    required this.canvasDot,
    required this.canvasLine,
    required this.glass,
    required this.glassHi,
    required this.glassLight,
  });

  static const dark = CvPalette(
    bg: Color(0xFF0E2233),
    bg2: Color(0xFF163149),
    bg3: Color(0xFF1F4163),
    border: Color(0x1AAEDDE4),
    borderHi: Color(0x38AEDDE4),
    ink: Color(0xFFEAF6F9),
    inkDim: Color(0xBDEAF6F9),
    inkFaint: Color(0x75EAF6F9),
    accent: Color(0xFF2BD9C4),
    accent2: Color(0xFF6DE6D8),
    // 18% alpha. Tuned down from 40% → 25% → 18% across iterations; at this
    // level the dark-theme hover lift reads as a hint, not a halo.
    accentGlow: Color(0x2E2BD9C4),
    accentSoft: Color(0x242BD9C4),
    accentFaint: Color(0x142BD9C4),
    accentTagBg: Color(0x242BD9C4),
    accentTagBorder: Color(0x472BD9C4),
    signal: Color(0xFFFFA570),
    signalSoft: Color(0x1FFFA570),
    signalBorder: Color(0x47FFA570),
    signalStrong: Color(0x66FFA570),
    signalInk: Color(0xFFFFA570),
    navBg: Color(0xC70E2233),
    modalOverlay: Color(0x99000000),
    pillBg: Color(0x0FAEDDE4),
    inverse: Color(0xFF0E2233),
    inverseInk: Color(0xFFEAF6F9),
    canvasDot: Color(0x8C2BD9C4),
    canvasLine: Color(0x2E2BD9C4),
    glass: Color(0x8C163149),
    glassHi: Color(0xA61F4163),
    glassLight: Color(0x0FAEDDE4),
  );

  static const light = CvPalette(
    bg: Color(0xFFF9F7F7),
    bg2: Color(0xFFF0EEF0),
    bg3: Color(0xFFDBE2EF),
    border: Color(0x1A112D4E),
    borderHi: Color(0x38112D4E),
    ink: Color(0xFF112D4E),
    inkDim: Color(0xB3112D4E),
    inkFaint: Color(0x6B112D4E),
    accent: Color(0xFF3F72AF),
    accent2: Color(0xFF112D4E),
    // 20% alpha (was 28%). Matches DESIGN.md spec for the hover-ambient token.
    accentGlow: Color(0x333F72AF),
    accentSoft: Color(0x1A3F72AF),
    accentFaint: Color(0x0F3F72AF),
    accentTagBg: Color(0x1A3F72AF),
    accentTagBorder: Color(0x383F72AF),
    signal: Color(0xFFC8401F),
    signalSoft: Color(0x14C8401F),
    signalBorder: Color(0x38C8401F),
    signalStrong: Color(0x59C8401F),
    // Darker brick variant of Sail-Burn Orange. Preserves the warm-temperature
    // identity of the signal while reaching ~8:1 on signalSoft surfaces.
    signalInk: Color(0xFF7A2710),
    navBg: Color(0xC7F9F7F7),
    modalOverlay: Color(0x73112D4E),
    pillBg: Color(0x0D112D4E),
    inverse: Color(0xFFF9F7F7),
    inverseInk: Color(0xFF112D4E),
    canvasDot: Color(0x803F72AF),
    canvasLine: Color(0x243F72AF),
    glass: Color(0x80FFFFFF),
    glassHi: Color(0xB3FFFFFF),
    glassLight: Color(0x0A112D4E),
  );

  @override
  CvPalette copyWith({
    Color? bg,
    Color? bg2,
    Color? bg3,
    Color? border,
    Color? borderHi,
    Color? ink,
    Color? inkDim,
    Color? inkFaint,
    Color? accent,
    Color? accent2,
    Color? accentGlow,
    Color? accentSoft,
    Color? accentFaint,
    Color? accentTagBg,
    Color? accentTagBorder,
    Color? signal,
    Color? signalSoft,
    Color? signalBorder,
    Color? signalStrong,
    Color? signalInk,
    Color? navBg,
    Color? modalOverlay,
    Color? pillBg,
    Color? inverse,
    Color? inverseInk,
    Color? canvasDot,
    Color? canvasLine,
    Color? glass,
    Color? glassHi,
    Color? glassLight,
  }) {
    return CvPalette(
      bg: bg ?? this.bg,
      bg2: bg2 ?? this.bg2,
      bg3: bg3 ?? this.bg3,
      border: border ?? this.border,
      borderHi: borderHi ?? this.borderHi,
      ink: ink ?? this.ink,
      inkDim: inkDim ?? this.inkDim,
      inkFaint: inkFaint ?? this.inkFaint,
      accent: accent ?? this.accent,
      accent2: accent2 ?? this.accent2,
      accentGlow: accentGlow ?? this.accentGlow,
      accentSoft: accentSoft ?? this.accentSoft,
      accentFaint: accentFaint ?? this.accentFaint,
      accentTagBg: accentTagBg ?? this.accentTagBg,
      accentTagBorder: accentTagBorder ?? this.accentTagBorder,
      signal: signal ?? this.signal,
      signalSoft: signalSoft ?? this.signalSoft,
      signalBorder: signalBorder ?? this.signalBorder,
      signalStrong: signalStrong ?? this.signalStrong,
      signalInk: signalInk ?? this.signalInk,
      navBg: navBg ?? this.navBg,
      modalOverlay: modalOverlay ?? this.modalOverlay,
      pillBg: pillBg ?? this.pillBg,
      inverse: inverse ?? this.inverse,
      inverseInk: inverseInk ?? this.inverseInk,
      canvasDot: canvasDot ?? this.canvasDot,
      canvasLine: canvasLine ?? this.canvasLine,
      glass: glass ?? this.glass,
      glassHi: glassHi ?? this.glassHi,
      glassLight: glassLight ?? this.glassLight,
    );
  }

  @override
  CvPalette lerp(ThemeExtension<CvPalette>? other, double t) {
    if (other is! CvPalette) return this;
    return CvPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      bg2: Color.lerp(bg2, other.bg2, t)!,
      bg3: Color.lerp(bg3, other.bg3, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderHi: Color.lerp(borderHi, other.borderHi, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkDim: Color.lerp(inkDim, other.inkDim, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentFaint: Color.lerp(accentFaint, other.accentFaint, t)!,
      accentTagBg: Color.lerp(accentTagBg, other.accentTagBg, t)!,
      accentTagBorder: Color.lerp(accentTagBorder, other.accentTagBorder, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      signalSoft: Color.lerp(signalSoft, other.signalSoft, t)!,
      signalBorder: Color.lerp(signalBorder, other.signalBorder, t)!,
      signalStrong: Color.lerp(signalStrong, other.signalStrong, t)!,
      signalInk: Color.lerp(signalInk, other.signalInk, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      modalOverlay: Color.lerp(modalOverlay, other.modalOverlay, t)!,
      pillBg: Color.lerp(pillBg, other.pillBg, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      inverseInk: Color.lerp(inverseInk, other.inverseInk, t)!,
      canvasDot: Color.lerp(canvasDot, other.canvasDot, t)!,
      canvasLine: Color.lerp(canvasLine, other.canvasLine, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      glassHi: Color.lerp(glassHi, other.glassHi, t)!,
      glassLight: Color.lerp(glassLight, other.glassLight, t)!,
    );
  }
}

/// Border-radius tokens from HTML `--r-md`, `--r-lg`, `--r-xl`, `--r-pill`.
class CvRadii {
  const CvRadii._();
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const pill = 999.0;
}

/// Layout breakpoints derived from the HTML media queries.
class Breakpoints {
  const Breakpoints._();
  static const mobile = 640.0;
  static const tablet = 900.0;
  static const desktop = 1200.0;
}

extension CvPaletteContext on BuildContext {
  /// Convenient accessor for the current [CvPalette].
  CvPalette get palette => Theme.of(this).extension<CvPalette>()!;
}

extension CvPaletteOn on CvPalette {
  /// Foreground color for any surface filled with [accent]. Always [bg] —
  /// `#0E2233` in dark, `#F9F7F7` in light — so contrast passes WCAG AA and
  /// nothing has to reach for `Colors.black` / `Colors.white`.
  Color get onAccent => bg;

  /// Foreground color for any surface filled with [ink]. Always [bg] for the
  /// same reason as [onAccent].
  Color get onInk => bg;

  /// Brand-tinted hover lift used on tactile surfaces (experience cards,
  /// project / publication links, primary CTAs). The system is flat at rest —
  /// this shadow appears only on hover or focus. Black drop shadows are banned.
  ///
  /// Geometry: blur 24, offset (0, 6). Earlier values (32 / 12) extended below
  /// the card too far and read as a halo on the larger experience surfaces,
  /// especially against deep navy in dark theme. Smaller, closer, quieter.
  List<BoxShadow> get hoverAmbient => [
        BoxShadow(
          color: accentGlow,
          blurRadius: 24,
          offset: const Offset(0, 6),
        ),
      ];
}

/// Honor the OS / browser `prefers-reduced-motion` signal. Forwarded by
/// Flutter through [MediaQuery.disableAnimationsOf]; widgets should branch on
/// this value to render static alternatives, not just shorter durations.
extension CvMotionContext on BuildContext {
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}
