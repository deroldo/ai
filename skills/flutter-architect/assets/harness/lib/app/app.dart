import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MaterialApp.router(theme: buildAppTheme(AppPalette.light), routerConfig: ref.watch(routerProvider));
}
