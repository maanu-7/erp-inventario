// Ejecuta las pruebas de la app y genera los informes con un solo comando:
//
//   dart run tool/pruebas.dart
//
// Desde inventario-app/inventario_app/. Deja en informes/flutter/ (raíz del
// repositorio, fuera de Git):
//   - resultados.json   resultados de flutter test (reporter JSON)
//   - junit.xml         los mismos resultados en formato JUnit
//   - lcov.info         cobertura de líneas
//   - cobertura/index.html  la cobertura en HTML, con las líneas sin cubrir
//
// Termina con código 1 si falla alguna prueba o si la cobertura de lib/modelo/
// está por debajo del umbral de rendimiento/paquete-a/umbrales.json.

import 'dart:convert';
import 'dart:io';

const _carpetaModelo = 'lib/modelo/';
const _versionJunitreport = '2.0.2';
final _raiz = Directory.current.parent.parent; // raíz del repositorio
final _salida = Directory('${_raiz.path}/informes/flutter');
final _umbrales = File('${_raiz.path}/rendimiento/paquete-a/umbrales.json');

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync() || !Directory('lib').existsSync()) {
    _salir('Ejecuta el script desde inventario-app/inventario_app/.');
  }
  if (!_umbrales.existsSync()) {
    _salir('No encuentro ${_umbrales.path}. ¿Está fusionado el ejercicio 1?');
  }
  _salida.createSync(recursive: true);
  // Rutas relativas: en Windows, «json:C:\…» confundiría el reporter con la «C:».
  const resultados = '../../informes/flutter/resultados.json';

  // 1. Pruebas con cobertura y resultados en JSON.
  final codigoPruebas = await _ejecutar('flutter', [
    'test',
    '--coverage',
    '--file-reporter',
    'json:$resultados',
  ]);

  // 2. JSON → JUnit (se genera también si alguna prueba falla).
  await _prepararJunitreport();
  final codigoJunit = await _ejecutar('dart', [
    'pub',
    'global',
    'run',
    'junitreport:tojunit',
    '--input',
    resultados,
    '--output',
    '../../informes/flutter/junit.xml',
  ]);

  final umbral = (jsonDecode(_umbrales.readAsStringSync())['cobertura']
          ['lineasModeloPctMin'] as num)
      .toDouble();

  // 3. Cobertura: copia de lcov.info y versión HTML.
  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) _salir('flutter test no ha generado coverage/lcov.info.');
  lcov.copySync('${_salida.path}/lcov.info');
  final ficheros = _leerLcov(lcov.readAsLinesSync());
  _escribirHtml(ficheros, umbral);

  // 4. Umbral de cobertura de la lógica (lib/modelo/).
  final modelo = ficheros.where((f) => f.ruta.startsWith(_carpetaModelo));
  final total = modelo.fold<int>(0, (s, f) => s + f.lineas.length);
  final cubiertas = modelo.fold<int>(0, (s, f) => s + f.cubiertas);
  final pct = total == 0 ? 0.0 : cubiertas * 100 / total;

  stdout.writeln('');
  stdout.writeln('Informes en ${_salida.path}');
  stdout.writeln(
    'Cobertura de $_carpetaModelo: ${pct.toStringAsFixed(1)} % '
    '($cubiertas de $total líneas) · umbral ${umbral.toStringAsFixed(0)} %',
  );

  var fallo = false;
  if (codigoPruebas != 0) {
    stderr.writeln('ERROR: alguna prueba ha fallado.');
    fallo = true;
  }
  if (codigoJunit != 0) {
    stderr.writeln('ERROR: no se ha podido generar junit.xml.');
    fallo = true;
  }
  if (pct < umbral) {
    stderr.writeln('ERROR: la cobertura de $_carpetaModelo no llega al umbral.');
    fallo = true;
  }
  exit(fallo ? 1 : 0);
}

/// Instala junitreport la primera vez. No va en pubspec.yaml porque necesita
/// intl 0.17 y la app usa intl 0.20; como herramienta global no hay conflicto.
Future<void> _prepararJunitreport() async {
  final lista = await Process.run('dart', [
    'pub',
    'global',
    'list',
  ], runInShell: true);
  if ('${lista.stdout}'.contains('junitreport $_versionJunitreport')) return;
  await _ejecutar('dart', [
    'pub',
    'global',
    'activate',
    'junitreport',
    _versionJunitreport,
  ]);
}

Future<int> _ejecutar(String programa, List<String> argumentos) async {
  stdout.writeln('\n> $programa ${argumentos.join(' ')}');
  final proceso = await Process.start(
    programa,
    argumentos,
    runInShell: true, // en Windows, flutter y dart son .bat
    mode: ProcessStartMode.inheritStdio,
  );
  return proceso.exitCode;
}

Never _salir(String mensaje) {
  stderr.writeln('ERROR: $mensaje');
  exit(1);
}

class _Fichero {
  _Fichero(this.ruta);
  final String ruta;
  final lineas = <int, int>{}; // número de línea → veces ejecutada
  int get cubiertas => lineas.values.where((v) => v > 0).length;
  double get pct => lineas.isEmpty ? 100 : cubiertas * 100 / lineas.length;
}

List<_Fichero> _leerLcov(List<String> lineas) {
  final ficheros = <_Fichero>[];
  _Fichero? actual;
  for (final linea in lineas) {
    if (linea.startsWith('SF:')) {
      actual = _Fichero(linea.substring(3).replaceAll('\\', '/'));
      ficheros.add(actual);
    } else if (linea.startsWith('DA:') && actual != null) {
      final partes = linea.substring(3).split(',');
      actual.lineas[int.parse(partes[0])] = int.parse(partes[1]);
    }
  }
  ficheros.sort((a, b) => a.ruta.compareTo(b.ruta));
  return ficheros;
}

void _escribirHtml(List<_Fichero> ficheros, double umbral) {
  const esc = HtmlEscape();
  final html = StringBuffer()
    ..writeln('<!DOCTYPE html><html lang="es"><head><meta charset="utf-8">')
    ..writeln('<title>Cobertura · inventario_app</title><style>')
    ..writeln('body{font-family:system-ui,sans-serif;margin:2rem;color:#222}')
    ..writeln('table{border-collapse:collapse}td,th{padding:.3rem .8rem;border-bottom:1px solid #ddd;text-align:left}')
    ..writeln('.ok{color:#1b7f3b}.ko{color:#b3261e}pre{font-size:13px;line-height:1.35;background:#fafafa;padding:.5rem}')
    ..writeln('.c{background:#e6f4ea}.n{background:#fce8e6}.num{color:#888;display:inline-block;width:3.5em}')
    ..writeln('</style></head><body>')
    ..writeln('<h1>Cobertura de líneas · inventario_app</h1>')
    ..writeln('<p>Generado el ${DateTime.now().toIso8601String().substring(0, 19)} desde coverage/lcov.info.</p>')
    ..writeln('<table><tr><th>Fichero</th><th>Líneas</th><th>Cubiertas</th><th>%</th></tr>');
  for (final f in ficheros) {
    final clase = f.pct >= umbral ? 'ok' : 'ko';
    html.writeln(
      '<tr><td><a href="#${_ancla(f.ruta)}">${esc.convert(f.ruta)}</a></td>'
      '<td>${f.lineas.length}</td><td>${f.cubiertas}</td>'
      '<td class="$clase">${f.pct.toStringAsFixed(1)} %</td></tr>',
    );
  }
  html.writeln('</table>');

  // Código fuente de lib/modelo/ con las líneas cubiertas (verde) y sin cubrir (rojo).
  for (final f in ficheros.where((f) => f.ruta.startsWith(_carpetaModelo))) {
    final fuente = File(f.ruta);
    if (!fuente.existsSync()) continue;
    html.writeln('<h2 id="${_ancla(f.ruta)}">${esc.convert(f.ruta)}</h2><pre>');
    final codigo = fuente.readAsLinesSync();
    for (var i = 0; i < codigo.length; i++) {
      final veces = f.lineas[i + 1];
      final clase = veces == null ? '' : (veces > 0 ? 'c' : 'n');
      html.writeln(
        '<span class="$clase"><span class="num">${i + 1}</span>'
        '${esc.convert(codigo[i])}</span>',
      );
    }
    html.writeln('</pre>');
  }
  html.writeln('</body></html>');

  final carpeta = Directory('${_salida.path}/cobertura')..createSync(recursive: true);
  File('${carpeta.path}/index.html').writeAsStringSync(html.toString());
}

String _ancla(String ruta) => ruta.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '-');
