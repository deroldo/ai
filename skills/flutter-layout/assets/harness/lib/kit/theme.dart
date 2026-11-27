import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'tokens.dart';

/// Papéis que o [ColorScheme] não tem.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.onTone,
  });

  final Color success, warning, info, onTone;

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? info, Color? onTone}) =>
      AppSemanticColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
        info: info ?? this.info,
        onTone: onTone ?? this.onTone,
      );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) => other == null
      ? this
      : AppSemanticColors(
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          info: Color.lerp(info, other.info, t)!,
          onTone: Color.lerp(onTone, other.onTone, t)!,
        );
}

/// Tom semântico: a cor entra na tela como tinta atrás do conteúdo.
enum AppTone {
  primary,
  secondary,
  success,
  warning,
  info,
  error,
  neutral;

  Color color(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final x = theme.extension<AppSemanticColors>()!;
    return switch (this) {
      primary => s.primary,
      secondary => s.secondary,
      success => x.success,
      warning => x.warning,
      info => x.info,
      error => s.error,
      neutral => s.onSurfaceVariant,
    };
  }

  Color tint(BuildContext context, [double alpha = tintAlpha]) => color(context).withValues(alpha: alpha);
}

/// Estilos que não são papéis do [TextTheme].
extension AppTextRoles on TextTheme {
  TextStyle get eyebrow => labelSmall!.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1);
  TextStyle get groupLabel => labelMedium!.copyWith(fontWeight: FontWeight.w700, letterSpacing: .8);
  TextStyle get money => titleMedium!.copyWith(fontWeight: FontWeight.w800);
}

TextTheme _textTheme(Color color, String? titleFont, String? bodyFont) {
  TextStyle s(double size, FontWeight w, double h, [double spacing = 0, String? family]) => TextStyle(
    fontFamily: family ?? bodyFont,
    fontSize: size,
    fontWeight: w,
    height: h,
    letterSpacing: spacing,
    color: color,
  );
  TextStyle t(double size, FontWeight w, double h, [double spacing = 0]) => s(size, w, h, spacing, titleFont);
  const r = FontWeight.w400, sb = FontWeight.w600, b = FontWeight.w700, xb = FontWeight.w800;
  return TextTheme(
    displayLarge: t(40, xb, 1.1, -.5),
    displayMedium: t(32, xb, 1.15, -.5),
    displaySmall: t(28, b, 1.2, -.3),
    headlineLarge: t(28, b, 1.2, -.3),
    headlineMedium: t(24, b, 1.25, -.2),
    headlineSmall: t(20, b, 1.3),
    titleLarge: t(18, b, 1.3),
    titleMedium: s(16, sb, 1.35),
    titleSmall: s(14, sb, 1.4),
    bodyLarge: s(16, r, 1.5),
    bodyMedium: s(14, r, 1.5),
    bodySmall: s(12, r, 1.45),
    labelLarge: s(14, sb, 1.2, .1),
    labelMedium: s(12, sb, 1.2, .2),
    labelSmall: s(11, sb, 1.2, .4),
  );
}

/// Estiliza os controles nativos, para que o controle cru já saia certo.
/// As famílias de fonte precisam estar empacotadas no app.
ThemeData buildAppTheme(AppPalette palette, {String? titleFont, String? bodyFont}) {
  final s = palette.scheme;
  final text = _textTheme(s.onSurface, titleFont, bodyFont);
  const control = RoundedRectangleBorder(borderRadius: AppRadius.brControl);
  OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: AppRadius.brControl,
    borderSide: BorderSide(color: color, width: width),
  );
  ButtonStyle button() => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(AppSize.target, AppSize.buttonMd)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpace.lg)),
    textStyle: WidgetStatePropertyAll(text.labelLarge),
    shape: const WidgetStatePropertyAll(control),
  );
  final focusSide = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused) ? BorderSide(color: s.primary, width: 2) : null,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: s,
    scaffoldBackgroundColor: palette.background,
    fontFamily: bodyFont,
    textTheme: text,
    extensions: [
      AppSemanticColors(
        success: palette.success,
        warning: palette.warning,
        info: palette.info,
        onTone: palette.onTone,
      ),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: s.surface,
      foregroundColor: s.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: .5,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    dividerTheme: DividerThemeData(color: s.outlineVariant, thickness: 1, space: 1),
    cardTheme: CardThemeData(
      color: s.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brCard,
        side: BorderSide(color: s.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: button()),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button().copyWith(
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.disabled) ? null : s.onSurface,
        ),
        side: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.focused)
              ? BorderSide(color: s.primary, width: 2)
              : BorderSide(color: s.outline),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: button().copyWith(side: focusSide)),
    iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: focusSide)),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: s.surfaceContainerLow,
      contentPadding: const EdgeInsets.all(AppSpace.lg),
      hintStyle: text.bodyMedium!.copyWith(color: s.onSurfaceVariant),
      labelStyle: text.bodyMedium!.copyWith(color: s.onSurfaceVariant),
      helperStyle: text.bodySmall!.copyWith(color: s.onSurfaceVariant),
      errorStyle: text.bodySmall!.copyWith(color: s.error),
      helperMaxLines: 3,
      errorMaxLines: 3,
      prefixIconColor: s.onSurfaceVariant,
      border: field(s.outlineVariant),
      enabledBorder: field(s.outlineVariant),
      focusedBorder: field(s.secondary, 1.6),
      errorBorder: field(s.error),
      focusedErrorBorder: field(s.error, 1.6),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: s.surfaceContainer,
      selectedColor: s.primaryContainer,
      checkmarkColor: s.onPrimaryContainer,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: text.labelLarge,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: s.inverseSurface,
      contentTextStyle: text.bodyMedium!.copyWith(color: s.onInverseSurface),
      shape: control,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: s.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brCard),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: s.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: s.inverseSurface, width: AppSize.sidebar),
    switchTheme: const SwitchThemeData(materialTapTargetSize: MaterialTapTargetSize.padded),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: s.inverseSurface, borderRadius: AppRadius.brControl),
      textStyle: text.bodySmall!.copyWith(color: s.onInverseSurface),
    ),
  );
}
