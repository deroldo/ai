import 'package:material_ui/material_ui.dart';

/// Escala base 4. Telas usam estes nomes, nunca números soltos.
abstract final class AppSpace {
  static const double xxs = 2, xs = 4, meta = 6, sm = 8, md = 12, lg = 16, xl = 20;
  static const double xl2 = 24, xl3 = 32, xl4 = 40, xl5 = 48, xl6 = 64;
  static const double screenH = lg;
  static const double section = xl2;
  static const double beforeSubmit = xl3;
}

/// Raio pelo papel: quanto maior o contêiner, maior o raio.
abstract final class AppRadius {
  static const double control = 12, card = 16, sheet = 20, panel = 24, pill = 999;
  static const BorderRadius brControl = BorderRadius.all(Radius.circular(control));
  static const BorderRadius brCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius brPanel = BorderRadius.all(Radius.circular(panel));
  static const BorderRadius brPill = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppSize {
  /// Larguras máximas de conteúdo.
  static const double narrow = 560, auth = 440, read = 720, wide = 1200;
  static const double sidebar = 264, sidePanel = 520;
  static const double buttonSm = 40, buttonMd = 48, buttonLg = 52;
  static const double icon = 24, iconSm = 20, iconMeta = 16;
  static const double avatar = 40, target = 48, tableMinWidth = 720;
  static const double navBar = 64, navItem = 44;
}

abstract final class AppBreakpoint {
  static const double compact = 600, expanded = 1024, large = 1440;
}

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration pulse = Duration(milliseconds: 900);
  static const Curve standard = Curves.easeOutCubic;

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Duração zero quando a pessoa pediu menos movimento.
  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Sombras recebem a cor de sombra do tema (a do texto tingido).
abstract final class AppShadow {
  static List<BoxShadow> card(ColorScheme s) => _layers(s, [(.06, 18, 8), (.04, 2, 1)]);
  static List<BoxShadow> panel(ColorScheme s) => _layers(s, [(.18, 40, 20), (.06, 10, 6)]);
  static List<BoxShadow> barUp(ColorScheme s) => _layers(s, [(.06, 12, -4)]);
  static List<BoxShadow> selected(ColorScheme s) => [
    BoxShadow(color: s.primary.withValues(alpha: .14), blurRadius: 16, offset: const Offset(0, 6)),
  ];

  static List<BoxShadow> _layers(ColorScheme s, List<(double, double, double)> layers) => [
    for (final (alpha, blur, y) in layers)
      BoxShadow(
        color: s.shadow.withValues(alpha: s.brightness == Brightness.dark ? alpha * 2.5 : alpha),
        blurRadius: blur,
        offset: Offset(0, y),
      ),
  ];
}
