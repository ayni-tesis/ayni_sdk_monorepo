import 'dart:convert';

import 'package:better_fullstack_app/validation/execution/validation_batch_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import '../bin/check_s2.dart' as report;

void main() {
  test('selects a complete S2 run after a thermal interruption', () async {
    String row(String run, String arm, int index) => jsonEncode({
      'scenarioId': 'S2-PERF-02',
      'phase': 'measured',
      'pairRunId': run,
      'condition': arm,
      'repetition': index,
      'caseId': 'case-$index',
      'inputSha256': 'hash-$index',
      'metadata': {'deviceModel': 'test'},
      'traceCaptureEnabled': arm == 'treatment' && index == 1,
      'telemetry': {'thermalStatusBefore': 0, 'thermalStatusAfter': 0},
      'outcome': 'error',
      'normalizedOutput': {},
    });
    final lines = [
      row('interrupted', 'control', 1),
      for (final arm in ['control', 'treatment'])
        for (var i = 1; i <= 300; i++) row('complete', arm, i),
    ];
    Future<report.Row> analyze(String? id) =>
        report.analyzeRun(Stream.fromIterable(lines), 'runs.jsonl', id);
    await expectLater(analyze(null), throwsFormatException);
    await expectLater(analyze('interrupted'), throwsFormatException);
    await expectLater(analyze('unknown'), throwsFormatException);
    final summary = await analyze('complete');
    expect(summary['pairRunId'], 'complete');
    expect(summary['control']['all']['attempts'], 300);
    expect(summary['traceMismatchPairs'], 1);
    expect(summary['coolPairs'], 299);
    lines.add(row('complete', 'control', 1));
    await expectLater(analyze('complete'), throwsFormatException);
  });

  test('S2 excludes missing or elevated thermal samples', () {
    report.Row row(int? t) => {
      'telemetry': {'thermalStatusBefore': 0, 'thermalStatusAfter': t},
    };
    for (final status in [null, 1, 3]) {
      expect(
        () => requireCoolDevice(status),
        throwsA(isA<ValidationBatchException>()),
      );
      expect(report.cool(row(status)), isFalse);
    }
    requireCoolDevice(0);
    expect(report.cool(row(0)), isTrue);
    expect(report.cool({}), isFalse);
  });

  test('only complete results meet the inclusive deadline', () {
    final full = {
      'outcome': 'success',
      'durationMicros': 500000,
      'normalizedOutput': {
        'Diagnóstico': {'type': 'classification'},
        'Objetos': {'type': 'detection', 'detections': []},
        'Revisar hoja': {'type': 'boolean'},
      },
    };
    final stats = report.summarize([
      full,
      {...full, 'durationMicros': 500001},
      {
        ...full,
        'outcome': 'error',
        'normalizedOutput': {
          'Diagnóstico': {'type': 'classification'},
        },
      },
    ]);
    expect(stats['within500ms'], 1);
    expect(stats['partial'], 1);
    expect(stats['attempts'], 3);
  });
}
