import 'package:better_fullstack_app/validation/execution/validation_batch_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import '../bin/check_s2.dart' as report;

void main() {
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
