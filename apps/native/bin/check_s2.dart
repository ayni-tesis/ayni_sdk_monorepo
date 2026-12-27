import 'dart:convert';
import 'dart:io';

typedef Row = Map<String, dynamic>;

bool complete(Row row) {
  if (row['outcome'] != 'success') return false;
  final outputs = row['normalizedOutput'] as Map;
  final types = outputs.values.map((value) => value['type']).toSet();
  return outputs.length == 3 &&
      types.containsAll(['classification', 'detection', 'boolean']);
}

bool cool(Row row) =>
    row['telemetry']?['thermalStatusBefore'] == 0 &&
    row['telemetry']?['thermalStatusAfter'] == 0;

Map<String, Object> summarize(List<Row> rows) {
  final times =
      rows.where(complete).map((r) => r['durationMicros'] as int).toList()
        ..sort();
  if (times.isNotEmpty && times.first < 0) {
    throw const FormatException('Duración negativa');
  }
  return {
    'attempts': rows.length,
    'complete': times.length,
    'partial': rows
        .where((r) => !complete(r) && (r['normalizedOutput'] as Map).isNotEmpty)
        .length,
    'within500ms': times.where((t) => t <= 500000).length,
    if (times.isNotEmpty) 'p50Micros': times[(times.length - 1) ~/ 2],
    if (times.isNotEmpty) 'p95Micros': times[(times.length * .95).ceil() - 1],
  };
}

Future<void> main(List<String> args) async {
  const option = '--pair-run-id=';
  final selected = args.isNotEmpty && args.first.startsWith(option)
      ? args.first.substring(option.length)
      : null;
  final paths = selected == null ? args : args.skip(1);
  if (selected != null && selected.trim().isEmpty) {
    throw ArgumentError('Indica un pairRunId.');
  }
  if (paths.isEmpty) {
    throw ArgumentError('Indica un archivo JSONL.');
  }
  for (final path in paths) {
    final lines = File(
      path,
    ).openRead().transform(utf8.decoder).transform(const LineSplitter());
    stdout.writeln(jsonEncode(await analyzeRun(lines, path, selected)));
  }
}

Future<Row> analyzeRun(
  Stream<String> lines,
  String path,
  String? selected,
) async {
  final arms = {'control': <int, Row>{}, 'treatment': <int, Row>{}};
  final runs = <String>{};
  final ids = <String>{};
  await for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final row = jsonDecode(line) as Row;
    if (row['scenarioId'] != 'S2-PERF-02' || row['phase'] != 'measured') {
      continue;
    }
    final id = row['pairRunId'];
    if (id is! String || id.trim().isEmpty) {
      throw FormatException('Falta pairRunId en $path');
    }
    ids.add(id);
    if (id != (selected ?? ids.first)) continue;
    runs.add(
      jsonEncode([
        row['pairRunId'],
        row['metadata'],
        row['datasetSha256'],
        row['modelArtifacts'],
        row['backend'],
      ]),
    );
    final arm = arms[row['condition']];
    final index = row['repetition'] as int;
    if (arm == null || arm.containsKey(index) || index < 1 || index > 300) {
      throw FormatException('Condición o repetición inválida en $path');
    }
    arm[index] = row;
  }
  if (ids.isNotEmpty &&
      (selected == null ? ids.length > 1 : !ids.contains(selected))) {
    throw FormatException(
      'Selecciona --pair-run-id=<id> para $path. Disponibles: ${ids.join(", ")}',
    );
  }
  if (runs.length != 1 || arms.values.any((arm) => arm.length != 300)) {
    throw FormatException(
      'Se requieren 300 pares de una sola corrida con los mismos recursos en $path',
    );
  }
  final eligible = <int>[];
  var identical = 0;
  var traceMismatches = 0;
  for (final i in arms['control']!.keys) {
    final a = arms['control']![i]!;
    final b = arms['treatment']![i]!;
    if (a['caseId'] != b['caseId'] || a['inputSha256'] != b['inputSha256']) {
      throw FormatException('Entrada distinta en el par $i');
    }
    if (a['traceCaptureEnabled'] != b['traceCaptureEnabled']) {
      traceMismatches++;
    }
    if (cool(a) &&
        cool(b) &&
        a['traceCaptureEnabled'] == false &&
        b['traceCaptureEnabled'] == false) {
      eligible.add(i);
    }
    if (complete(a) &&
        complete(b) &&
        jsonEncode(a['normalizedOutput']) ==
            jsonEncode(b['normalizedOutput'])) {
      identical++;
    }
  }
  return {
    'pairRunId': selected ?? ids.single,
    'device': arms['control']![1]!['metadata']['deviceModel'],
    'identicalCompleteJson': identical,
    'traceMismatchPairs': traceMismatches,
    'coolPairs': eligible.length,
    for (final arm in arms.entries)
      arm.key: {
        'all': summarize(arm.value.values.toList()),
        'cool': summarize([for (final i in eligible) arm.value[i]!]),
      },
  };
}
