import 'package:flutter_test/flutter_test.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

/// Marcas difíceis: amarelo, cinza, quase branca, quase preta e saturadas.
const brands = <String, Color>{
  'amarelo': Color(0xFFFFD600),
  'laranja': Color(0xFFFF7A1A),
  'menta': Color(0xFF06D6A0),
  'cinza': Color(0xFF888888),
  'quase branca': Color(0xFFFDFDF5),
  'quase preta': Color(0xFF050508),
  'vermelho': Color(0xFFFF0000),
  'azul': Color(0xFF0000FF),
  'verde limão': Color(0xFF00FF00),
};

void check(String name, AppPalette p) {
  final s = p.scheme;
  void atLeast(double min, String pair, Color fg, Color bg) =>
      expect(contrastRatio(fg, bg), greaterThanOrEqualTo(min), reason: '$name: $pair');

  for (final (tone, color) in [
    ('primary', s.primary),
    ('success', p.success),
    ('warning', p.warning),
    ('info', p.info),
    ('error', s.error),
  ]) {
    atLeast(4.5, '$tone/surface', color, s.surface);
    atLeast(4.5, '$tone/background', color, p.background);
    atLeast(4.5, '$tone/tinta', color, mix(s.surface, color, tintAlpha));
    atLeast(4.5, 'onTone/$tone', p.onTone, color);
  }
  atLeast(4.5, 'onPrimary', s.onPrimary, s.primary);
  atLeast(4.5, 'onPrimaryContainer', s.onPrimaryContainer, s.primaryContainer);
  atLeast(4.5, 'onSecondary', s.onSecondary, s.secondary);
  atLeast(4.5, 'secondary/surface', s.secondary, s.surface);
  atLeast(4.5, 'onError', s.onError, s.error);
  atLeast(7, 'onSurface/background', s.onSurface, p.background);
  atLeast(4.5, 'onSurfaceVariant/highest', s.onSurfaceVariant, s.surfaceContainerHighest);
  atLeast(4.5, 'onInverseSurface', s.onInverseSurface, s.inverseSurface);
  atLeast(4.5, 'inversePrimary', s.inversePrimary, s.inverseSurface);
}

void main() {
  test('paletas fallback têm contraste', () {
    check('clara', AppPalette.light);
    check('escura', AppPalette.dark);
  });

  for (final MapEntry(:key, :value) in brands.entries) {
    for (final brightness in Brightness.values) {
      test('marca $key (${brightness.name}) tem contraste', () {
        check(key, AppPalette.fromBrand(value, brightness: brightness));
      });
    }
  }

  test('neutros são tingidos e o cartão fica intacto', () {
    final p = AppPalette.fromBrand(const Color(0xFFFF0000));
    expect(p.background, isNot(AppPalette.light.background));
    expect(p.scheme.surface, AppPalette.light.scheme.surface);
  });
}
