/// Regras de camada verificáveis. Copie para `test/` do app.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _directive = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);

/// Resolve um import para caminho relativo a `lib/`, ou mantém `package:`/`dart:`.
String _resolve(String from, String uri, String package) {
  if (uri.startsWith('package:$package/')) return uri.substring('package:$package/'.length);
  if (uri.contains(':')) return uri;
  return Uri.parse('/$from').resolve(uri).path.substring(1);
}

/// `files`: caminho relativo a `lib/` → conteúdo.
List<String> violations(Map<String, String> files, String package) {
  final found = <String>[];
  for (final MapEntry(key: path, value: source) in files.entries) {
    final imports = [for (final m in _directive.allMatches(source)) _resolve(path, m[1]!, package)];
    final parts = path.split('/');
    final feature = parts.length > 2 && parts.first == 'features' ? parts[1] : null;
    final layer = feature != null && parts.length > 3 ? parts[2] : null;
    void forbid(bool Function(String) bad, String rule) {
      for (final i in imports.where(bad)) {
        found.add('$path importa $i: $rule');
      }
    }

    bool ui(String i) =>
        i.startsWith('package:material_ui/') ||
        i.startsWith('package:flutter/material') ||
        i.startsWith('package:flutter/cupertino') ||
        i.startsWith('package:flutter/widgets') ||
        i.startsWith('package:go_router/') ||
        i.contains('/kit/');
    bool riverpod(String i) => i.contains('riverpod');
    bool data(String i) => i.startsWith('features/') && i.contains('/data/');

    if (feature != null && !const {'data', 'domain', 'ui'}.contains(layer)) {
      found.add('$path: arquivo de feature fica em data/, domain/ ou ui/');
    }
    if (!path.startsWith('core/network/')) {
      forbid(
        (i) => i.startsWith('package:dio/') || i.startsWith('package:http/'),
        'transporte HTTP só em core/network',
      );
    }
    forbid(
      (i) => i.endsWith('flutter_riverpod/legacy.dart') || i.endsWith('riverpod/legacy.dart'),
      'API legada do Riverpod',
    );
    if (layer == 'domain') {
      forbid(
        (i) =>
            i.startsWith('package:') ||
            i.contains('/data/') ||
            i.contains('/ui/') ||
            i.startsWith('core/ui/'),
        'domain é Dart puro',
      );
    }
    if (layer == 'data') {
      forbid((i) => ui(i) || i.contains('/ui/') || i.startsWith('core/ui/'), 'data não conhece UI');
      if (path.endsWith('_repository.dart')) {
        forbid((i) => i.endsWith('_repository.dart'), 'repositório não conhece outro repositório');
      }
    }
    if (path.endsWith('_view_model.dart')) {
      forbid(
        (i) => ui(i) || i.endsWith('_service.dart') || i.startsWith('core/network/'),
        'view model fala só com repositório (ou use case) e não conhece widgets',
      );
    } else if (layer == 'ui') {
      forbid((i) => data(i) || i.startsWith('core/network/'), 'só o view model fala com a camada de dados');
    }
    if (path.endsWith('_view.dart') || path.contains('/ui/widgets/')) {
      forbid(
        (i) => riverpod(i) || i.startsWith('package:go_router/'),
        'view recebe valores e callbacks; Riverpod e rota ficam na page',
      );
    }
    if (feature != null) {
      forbid((i) {
        if (!i.startsWith('features/') || i.startsWith('features/$feature/')) return false;
        return !i.contains('/domain/');
      }, 'de outra feature só se importa domain');
      forbid(
        (i) => i.startsWith('app/') && i != 'app/routes.dart',
        'de app/ a feature só importa routes.dart',
      );
    }
    if (path.startsWith('core/')) {
      forbid((i) => i.startsWith('features/') || i.startsWith('app/'), 'core não depende de feature');
    }
  }
  return found;
}

void main() {
  test('o app respeita as camadas', () {
    final package = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;
    final files = {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          f.path.replaceAll(r'\', '/').substring('lib/'.length): f.readAsStringSync(),
    };
    expect(files, isNotEmpty);
    expect(violations(files, package), isEmpty);
  });

  // Garante que as regras de fato pegam as violações.
  final bad = <String, (String, String)>{
    'view model com widget': (
      'features/a/ui/a_view_model.dart',
      "import 'package:material_ui/material_ui.dart';",
    ),
    'view model com service': ('features/a/ui/a_view_model.dart', "import '../data/a_service.dart';"),
    'page com repositório': ('features/a/ui/a_page.dart', "import '../data/a_repository.dart';"),
    'view com riverpod': (
      'features/a/ui/a_view.dart',
      "import 'package:flutter_riverpod/flutter_riverpod.dart';",
    ),
    'dio fora do cliente': ('features/a/data/a_service.dart', "import 'package:dio/dio.dart';"),
    'domain com flutter': ('features/a/domain/a.dart', "import 'package:flutter/foundation.dart';"),
    'data com UI': ('features/a/data/a_repository.dart', "import '../ui/a_view_model.dart';"),
    'repositório com repositório': ('features/a/data/a_repository.dart', "import 'b_repository.dart';"),
    'outra feature': ('features/a/ui/a_page.dart', "import '../../b/ui/b_page.dart';"),
    'outra feature por package': (
      'features/a/ui/a_page.dart',
      "import 'package:app/features/b/ui/b_view.dart';",
    ),
    'core com feature': ('core/ui/x.dart', "import '../../features/a/domain/a.dart';"),
    'legado': ('features/a/ui/a_view_model.dart', "import 'package:flutter_riverpod/legacy.dart';"),
    'pasta fora do padrão': ('features/a/helpers/x.dart', ''),
  };
  for (final MapEntry(key: name, value: (path, source)) in bad.entries) {
    test('regra pega: $name', () => expect(violations({path: source}, 'app'), isNotEmpty));
  }

  test('regra aceita imports permitidos', () {
    expect(
      violations({
        'features/a/ui/a_page.dart': "import '../../../app/routes.dart';\nimport '../../b/domain/b.dart';",
        'features/a/ui/a_view_model.dart': "import '../data/a_repository.dart';",
        'core/network/api_client.dart': "import 'package:dio/dio.dart';",
      }, 'app'),
      isEmpty,
    );
  });
}
