import 'dart:io';

/// Archivo de `lib/` (ruta relativa al proyecto, p. ej. `lib/app/di/app_di.dart`)
/// → archivos de `lib/` que importa o exporta.
typedef ImportGraph = Map<String, Set<String>>;

const String _sharedModule = 'profile';
const String _libPrefix = 'lib/';
const String _packagePrefix = 'package:running/';
const String _mainFile = 'lib/main.dart';

final RegExp _directivePattern = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Lee todos los `.dart` de [libDirectory] y arma el grafo de imports internos.
ImportGraph readImportGraph(Directory libDirectory) {
  final ImportGraph graph = {};

  for (final file in _dartFilesIn(libDirectory)) {
    final String source = _toProjectPath(file.path);
    graph[source] = _internalTargetsOf(source, file.readAsStringSync());
  }

  return graph;
}

Iterable<File> _dartFilesIn(Directory directory) {
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
}

String _toProjectPath(String path) {
  final String normalized = path.replaceAll(r'\', '/');
  final int libIndex = normalized.lastIndexOf('/$_libPrefix');

  return libIndex == -1 ? normalized : normalized.substring(libIndex + 1);
}

Set<String> _internalTargetsOf(String source, String content) {
  return _directivePattern
      .allMatches(content)
      .map((match) => _resolveUri(source, match.group(1)!))
      .whereType<String>()
      .toSet();
}

/// Devuelve la ruta en `lib/` del URI, o `null` si apunta fuera del proyecto.
String? _resolveUri(String source, String uri) {
  if (uri.startsWith(_packagePrefix)) {
    return '$_libPrefix${uri.substring(_packagePrefix.length)}';
  }
  if (uri.contains(':')) {
    return null;
  }

  return _normalizePath('${_directoryOf(source)}/$uri');
}

String _directoryOf(String path) => path.substring(0, path.lastIndexOf('/'));

String _normalizePath(String path) {
  final List<String> segments = [];

  for (final segment in path.split('/')) {
    if (segment == '..') {
      segments.removeLast();
    } else if (segment != '.' && segment.isNotEmpty) {
      segments.add(segment);
    }
  }

  return segments.join('/');
}

/// Zona de `lib/` a la que pertenece un archivo.
enum LibArea { app, core, shared, devTools, modules, main, other }

LibArea areaOf(String path) {
  if (path == _mainFile) {
    return LibArea.main;
  }

  return switch (_segmentAt(path, 1)) {
    'app' => LibArea.app,
    'core' => LibArea.core,
    'shared' => LibArea.shared,
    'dev_tools' => LibArea.devTools,
    'modules' => LibArea.modules,
    _ => LibArea.other,
  };
}

/// Nombre del módulo (`lib/modules/<módulo>/...`), o `null` fuera de `modules/`.
String? moduleOf(String path) {
  return areaOf(path) == LibArea.modules ? _segmentAt(path, 2) : null;
}

/// Nombre de la feature (`lib/modules/<módulo>/<feature>/...`), o `null` si el
/// archivo está en la raíz del módulo (p. ej. `<módulo>_module.dart`).
String? featureOf(String path) {
  final List<String> segments = path.split('/');
  final bool isInsideFeature =
      areaOf(path) == LibArea.modules && segments.length > 4;

  return isInsideFeature ? segments[3] : null;
}

bool isPublicApi(String path) {
  final String? module = moduleOf(path);

  return module != null && path == 'lib/modules/$module/${module}_module.dart';
}

String? _segmentAt(String path, int index) {
  final List<String> segments = path.split('/');

  return segments.length > index ? segments[index] : null;
}

/// Regla 1: `core/` y `shared/` no importan `app/` ni `modules/`.
List<String> coreAndSharedViolations(ImportGraph graph) {
  return _violations(graph, (source, target) {
    final bool isBase = {LibArea.core, LibArea.shared}.contains(areaOf(source));
    final bool reachesUpperLayer = {
      LibArea.app,
      LibArea.modules,
    }.contains(areaOf(target));

    return isBase && reachesUpperLayer;
  });
}

/// Regla 2: `profile` no importa otro módulo ni `app/`.
List<String> sharedModuleViolations(ImportGraph graph) {
  return _violations(graph, (source, target) {
    if (moduleOf(source) != _sharedModule) {
      return false;
    }

    return areaOf(target) == LibArea.app || _isOtherModule(source, target);
  });
}

/// Regla 3: un módulo de negocio no importa otro módulo de negocio (salvo
/// `profile`) ni `app/`.
List<String> crossModuleViolations(ImportGraph graph) {
  return _violations(graph, (source, target) {
    final String? sourceModule = moduleOf(source);
    if (sourceModule == null || sourceModule == _sharedModule) {
      return false;
    }

    final bool reachesBusinessModule =
        _isOtherModule(source, target) && moduleOf(target) != _sharedModule;

    return areaOf(target) == LibArea.app || reachesBusinessModule;
  });
}

/// Regla 4: desde fuera de un módulo solo se importa su `<módulo>_module.dart`.
/// Excepción: `dev_tools/` puede importar archivos internos (seeders).
List<String> internalFileViolations(ImportGraph graph) {
  return _violations(graph, (source, target) {
    if (areaOf(source) == LibArea.devTools || moduleOf(target) == null) {
      return false;
    }

    final bool isOutsideTargetModule = moduleOf(source) != moduleOf(target);

    return isOutsideTargetModule && !isPublicApi(target);
  });
}

/// Regla 5: no hay ciclos de imports entre features de un mismo módulo.
List<String> featureCycleViolations(ImportGraph graph) {
  final Map<String, Set<String>> featureGraph = _featureGraph(graph);

  return featureGraph.keys
      .map((feature) => _cycleFrom(feature, featureGraph))
      .whereType<String>()
      .toSet()
      .toList();
}

/// Regla 6: solo `main.dart` y `dev_tools/` importan `dev_tools/`.
List<String> devToolsViolations(ImportGraph graph) {
  return _violations(graph, (source, target) {
    final bool allowedSource = {
      LibArea.main,
      LibArea.devTools,
    }.contains(areaOf(source));

    return areaOf(target) == LibArea.devTools && !allowedSource;
  });
}

bool _isOtherModule(String source, String target) {
  final String? targetModule = moduleOf(target);

  return targetModule != null && targetModule != moduleOf(source);
}

List<String> _violations(
  ImportGraph graph,
  bool Function(String source, String target) breaksRule,
) {
  return [
    for (final MapEntry(key: source, value: targets) in graph.entries)
      for (final target in targets)
        if (breaksRule(source, target)) '$source → $target',
  ]..sort();
}

/// Grafo `<módulo>/<feature>` → features del mismo módulo que importa.
Map<String, Set<String>> _featureGraph(ImportGraph graph) {
  final Map<String, Set<String>> featureGraph = {};

  for (final MapEntry(key: source, value: targets) in graph.entries) {
    final String? sourceFeature = _qualifiedFeature(source);
    if (sourceFeature == null) {
      continue;
    }

    final Set<String> edges = featureGraph.putIfAbsent(sourceFeature, () => {});
    for (final target in targets) {
      final String? targetFeature = _qualifiedFeature(target);
      final bool isSiblingFeature =
          targetFeature != null &&
          targetFeature != sourceFeature &&
          moduleOf(target) == moduleOf(source);

      if (isSiblingFeature) {
        edges.add(targetFeature);
      }
    }
  }

  return featureGraph;
}

String? _qualifiedFeature(String path) {
  final String? feature = featureOf(path);

  return feature == null ? null : '${moduleOf(path)}/$feature';
}

/// Devuelve el ciclo que pasa por [start] (p. ej. `pet/a → pet/b → pet/a`),
/// o `null` si no hay.
String? _cycleFrom(String start, Map<String, Set<String>> featureGraph) {
  final List<List<String>> pending = [
    [start],
  ];

  while (pending.isNotEmpty) {
    final List<String> path = pending.removeLast();

    for (final next in featureGraph[path.last] ?? const <String>{}) {
      if (next == start) {
        return _describeCycle([...path, start]);
      }
      if (!path.contains(next)) {
        pending.add([...path, next]);
      }
    }
  }

  return null;
}

/// Representa el ciclo empezando por su feature menor, para no repetirlo.
String _describeCycle(List<String> cycle) {
  final List<String> nodes = cycle.sublist(0, cycle.length - 1);
  final String first = ([...nodes]..sort()).first;
  final int offset = nodes.indexOf(first);
  final List<String> rotated = [
    ...nodes.sublist(offset),
    ...nodes.sublist(0, offset),
  ];

  return [...rotated, first].join(' → ');
}

/// Archivo de `lib/` → paquetes externos que importa (`package:<nombre>/`).
typedef PackageImports = Map<String, Set<String>>;

final RegExp _packageImportPattern = RegExp(
  r'''^\s*import\s+['"]package:([^/'"]+)/''',
  multiLine: true,
);

/// Lee todos los `.dart` de [libDirectory] y anota los paquetes que importan.
PackageImports readPackageImports(Directory libDirectory) {
  final PackageImports imports = {};

  for (final file in _dartFilesIn(libDirectory)) {
    imports[_toProjectPath(file.path)] = _packageImportPattern
        .allMatches(file.readAsStringSync())
        .map((match) => match.group(1)!)
        .toSet();
  }

  return imports;
}

/// Paquetes que solo puede importar un archivo: su adaptador en
/// `core/infrastructure/`.
const Map<String, String> kIsolatedPackages = {
  'freerasp':
      'lib/core/infrastructure/security/free_rasp_security_monitor.dart',
};

/// Regla 7: un paquete aislado solo se importa desde su adaptador.
List<String> isolatedPackageViolations(PackageImports imports) {
  final List<String> violations = [];

  for (final entry in imports.entries) {
    for (final package in entry.value) {
      final String? adapter = kIsolatedPackages[package];
      if (adapter != null && adapter != entry.key) {
        violations.add('${entry.key} → package:$package');
      }
    }
  }

  return violations..sort();
}
