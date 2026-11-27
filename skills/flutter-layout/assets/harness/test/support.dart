import 'package:flutter_test/flutter_test.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(360, 800),
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final palette = AppPalette.fromBrand(const Color(0xFFFF7A1A), brightness: brightness);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(palette),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

/// Avança o tempo sem `pumpAndSettle` (skeleton e spinner animam para sempre).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
