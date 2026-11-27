import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/config/retry.dart';

void main() => runApp(const ProviderScope(retry: noRetry, child: App()));
