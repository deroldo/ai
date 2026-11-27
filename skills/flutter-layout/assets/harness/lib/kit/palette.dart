import 'package:material_ui/material_ui.dart';

/// Razão de contraste WCAG entre duas cores opacas.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + .05) / (lo + .05);
}

/// [color] com [amount] de opacidade composta sobre [base].
Color mix(Color base, Color color, double amount) => Color.alphaBlend(color.withValues(alpha: amount), base);

const double tintAlpha = .12;

/// Caminha a luminosidade de [color], no próprio matiz, até [passes] aceitar.
Color _walk(Color color, bool darken, bool Function(Color) passes) {
  var hsl = HSLColor.fromColor(color);
  var current = color;
  while (!passes(current)) {
    final next = (hsl.lightness + (darken ? -.01 : .01)).clamp(0.0, 1.0);
    if (next == hsl.lightness) break;
    hsl = hsl.withLightness(next);
    current = hsl.toColor();
  }
  return current;
}

const _white = Color(0xFFFFFFFF);
const _ink = Color(0xFF1C1E21);

Color _bestOn(Color bg) => contrastRatio(_white, bg) >= contrastRatio(_ink, bg) ? _white : _ink;

/// Paleta completa do produto. Hex só existe neste arquivo.
@immutable
class AppPalette {
  const AppPalette({
    required this.scheme,
    required this.background,
    required this.success,
    required this.warning,
    required this.info,
    required this.onTone,
  });

  final ColorScheme scheme;
  final Color background, success, warning, info, onTone;

  static const AppPalette light = AppPalette(
    background: Color(0xFFF6F6F4),
    success: Color(0xFF176B3D),
    warning: Color(0xFF8A5100),
    info: Color(0xFF255A91),
    onTone: _white,
    scheme: ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF2F4B7C),
      onPrimary: _white,
      primaryContainer: Color(0xFFE3EAF6),
      onPrimaryContainer: Color(0xFF142A4D),
      secondary: Color(0xFF0C6B62),
      onSecondary: _white,
      secondaryContainer: Color(0xFFD5F0EC),
      onSecondaryContainer: Color(0xFF063F39),
      error: Color(0xFFA9263B),
      onError: _white,
      errorContainer: Color(0xFFFCE8EB),
      onErrorContainer: Color(0xFF7A1424),
      surface: _white,
      onSurface: _ink,
      surfaceContainerLowest: _white,
      surfaceContainerLow: Color(0xFFF6F6F4),
      surfaceContainer: Color(0xFFEFEFEC),
      surfaceContainerHigh: Color(0xFFE6E6E2),
      surfaceContainerHighest: Color(0xFFDCDCD7),
      onSurfaceVariant: Color(0xFF50555B),
      outline: Color(0xFFC9CCCF),
      outlineVariant: Color(0xFFE3E5E7),
      inverseSurface: Color(0xFF2A2D31),
      onInverseSurface: Color(0xFFF1F1EF),
      inversePrimary: Color(0xFF9DB8E8),
      shadow: Color(0xFF0E1B1A),
      scrim: Color(0xFF000000),
    ),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF121315),
    success: Color(0xFF6CCB93),
    warning: Color(0xFFF2B65C),
    info: Color(0xFF8CB8E8),
    onTone: _ink,
    scheme: ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF9DB8E8),
      onPrimary: Color(0xFF10284F),
      primaryContainer: Color(0xFF26406B),
      onPrimaryContainer: Color(0xFFDCE6F8),
      secondary: Color(0xFF5FD0C2),
      onSecondary: Color(0xFF003731),
      secondaryContainer: Color(0xFF0F4F48),
      onSecondaryContainer: Color(0xFFC9F2EC),
      error: Color(0xFFF08C9B),
      onError: Color(0xFF4D0A15),
      errorContainer: Color(0xFF6B1B28),
      onErrorContainer: Color(0xFFFDDDE2),
      surface: Color(0xFF1A1C1F),
      onSurface: Color(0xFFECEDEE),
      surfaceContainerLowest: Color(0xFF0E0F11),
      surfaceContainerLow: Color(0xFF1A1C1F),
      surfaceContainer: Color(0xFF212428),
      surfaceContainerHigh: Color(0xFF2A2D32),
      surfaceContainerHighest: Color(0xFF34383D),
      onSurfaceVariant: Color(0xFFB4B9C0),
      outline: Color(0xFF4A4F56),
      outlineVariant: Color(0xFF30343A),
      inverseSurface: Color(0xFFECEDEE),
      onInverseSurface: _ink,
      inversePrimary: Color(0xFF2F4B7C),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
    ),
  );

  /// Deriva a paleta de uma única cor de marca: neutros tingidos e contraste
  /// garantido por conta, então nenhuma marca é recusada (white-label).
  factory AppPalette.fromBrand(Color brand, {Brightness brightness = Brightness.light}) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? dark : light;
    final s = base.scheme;

    // 1. Neutros tingidos. `surface` fica intacta para o cartão se destacar.
    Color tinted(Color c, double a) => mix(c, brand, a);
    final background = tinted(base.background, .05);
    final highest = tinted(s.surfaceContainerHighest, .11);
    final inverse = _walk(
      tinted(s.inverseSurface, isDark ? .10 : .35),
      !isDark,
      (c) => contrastRatio(s.onInverseSurface, c) >= 7,
    );

    // 2. Texto reconferido contra a camada mais escura (ou mais clara).
    final onSurface = _walk(tinted(s.onSurface, .24), !isDark, (c) => contrastRatio(c, background) >= 7);
    final onVariant = _walk(
      tinted(s.onSurfaceVariant, .25),
      !isDark,
      (c) => contrastRatio(c, highest) >= 4.5,
    );

    // 3. Cor de ação: legível como texto, inclusive sobre a própria tinta.
    Color readable(Color color) => _walk(color, !isDark, (c) {
      return [
        s.surface,
        background,
        mix(s.surface, c, tintAlpha),
        mix(background, c, tintAlpha),
      ].every((bg) => contrastRatio(c, bg) >= 4.5);
    });
    final primary = readable(brand);
    final container = mix(s.surface, primary, isDark ? .28 : .12);
    final onContainer = _walk(primary, !isDark, (c) => contrastRatio(c, container) >= 4.5);
    final inversePrimary = _walk(brand, isDark, (c) => contrastRatio(c, inverse) >= 4.5);

    return AppPalette(
      background: background,
      success: readable(base.success),
      warning: readable(base.warning),
      info: readable(base.info),
      onTone: base.onTone,
      scheme: s.copyWith(
        primary: primary,
        onPrimary: _bestOn(primary),
        primaryContainer: container,
        onPrimaryContainer: onContainer,
        error: readable(s.error),
        surfaceContainerLow: tinted(s.surfaceContainerLow, isDark ? .03 : .04),
        surfaceContainer: tinted(s.surfaceContainer, .06),
        surfaceContainerHigh: tinted(s.surfaceContainerHigh, .09),
        surfaceContainerHighest: highest,
        onSurface: onSurface,
        onSurfaceVariant: onVariant,
        outline: tinted(s.outline, .18),
        outlineVariant: tinted(s.outlineVariant, .14),
        inverseSurface: inverse,
        inversePrimary: inversePrimary,
        shadow: isDark ? s.shadow : onSurface,
      ),
    );
  }
}
