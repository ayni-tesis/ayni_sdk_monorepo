import 'package:better_fullstack_app/validation/models/validation_run_telemetry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips telemetry fields and omits null values', () {
    final telemetry = ValidationRunTelemetry(
      cpuTimeMs: 42,
      rssBytesBefore: 1000,
      rssBytesAfter: 1200,
      processPeakRssBytes: 1500,
      nativeHeapBytesBefore: 400,
      nativeHeapBytesAfter: 450,
      thermalStatusBefore: 0,
      thermalStatusAfter: 1,
      batteryTempTenthsCBefore: 315,
      batteryTempTenthsCAfter: 318,
      batteryChargeMicroAhBefore: 2500000,
      batteryChargeMicroAhAfter: 2499000,
      batteryVoltageMvBefore: 4100,
      batteryVoltageMvAfter: 4095,
      batteryPluggedBefore: 0,
      batteryPluggedAfter: 0,
    );

    final encoded = telemetry.toJson();
    expect(encoded.length, 16);
    expect(ValidationRunTelemetry.fromJson(encoded), telemetry);

    final sparse = ValidationRunTelemetry(cpuTimeMs: 5, rssBytesBefore: 100);
    expect(sparse.toJson(), {'cpuTimeMs': 5, 'rssBytesBefore': 100});
    expect(ValidationRunTelemetry.fromJson(sparse.toJson()), sparse);
  });

  test('rejects unknown, non-integer, and negative fields', () {
    expect(
      () => ValidationRunTelemetry.fromJson({'unknownField': 1}),
      throwsFormatException,
    );
    expect(
      () => ValidationRunTelemetry.fromJson({'cpuTimeMs': null}),
      throwsFormatException,
    );
    expect(
      () => ValidationRunTelemetry.fromJson({'cpuTimeMs': 1.5}),
      throwsFormatException,
    );
    expect(
      () => ValidationRunTelemetry.fromJson({'cpuTimeMs': '12'}),
      throwsFormatException,
    );
    expect(
      () => ValidationRunTelemetry.fromJson({'cpuTimeMs': -1}),
      throwsFormatException,
    );
    final subZero = ValidationRunTelemetry(
      batteryTempTenthsCBefore: -5,
      batteryTempTenthsCAfter: -2,
    );
    expect(ValidationRunTelemetry.fromJson(subZero.toJson()), subZero);

    final legacy = ValidationRunTelemetry.fromJson({
      'cpuTimeMs': 7,
      'maxRssBytes': 2048,
    });
    expect(legacy.processPeakRssBytes, 2048);
    expect(legacy.toJson(), {'cpuTimeMs': 7, 'processPeakRssBytes': 2048});

    expect(
      () => ValidationRunTelemetry(nativeHeapBytesAfter: -10),
      throwsFormatException,
    );
  });

  group('fromSnapshots', () {
    test('returns null when both snapshots are null', () {
      expect(ValidationRunTelemetry.fromSnapshots(null, null), isNull);
    });

    test('computes cpuTimeMs delta and processPeakRssBytes across snapshots', () {
      const before = ValidationTelemetrySnapshot(
        cpuTimeMs: 100,
        rssBytes: 2000,
        processPeakRssBytes: 2500,
        nativeHeapBytes: 500,
        thermalStatus: 0,
        batteryTempTenthsC: 300,
        batteryChargeMicroAh: 1800000,
        batteryVoltageMv: 4050,
        batteryPlugged: 2,
      );
      const after = ValidationTelemetrySnapshot(
        cpuTimeMs: 135,
        rssBytes: 2300,
        processPeakRssBytes: 2400,
        nativeHeapBytes: 620,
        thermalStatus: 1,
        batteryTempTenthsC: 305,
        batteryChargeMicroAh: 1799500,
        batteryVoltageMv: 4045,
        batteryPlugged: 2,
      );

      final telemetry = ValidationRunTelemetry.fromSnapshots(before, after)!;
      expect(telemetry.cpuTimeMs, 35);
      expect(telemetry.rssBytesBefore, 2000);
      expect(telemetry.rssBytesAfter, 2300);
      expect(telemetry.processPeakRssBytes, 2500);
      expect(telemetry.nativeHeapBytesBefore, 500);
      expect(telemetry.nativeHeapBytesAfter, 620);
      expect(telemetry.thermalStatusBefore, 0);
      expect(telemetry.thermalStatusAfter, 1);
      expect(telemetry.batteryTempTenthsCBefore, 300);
      expect(telemetry.batteryTempTenthsCAfter, 305);
      expect(telemetry.batteryChargeMicroAhBefore, 1800000);
      expect(telemetry.batteryChargeMicroAhAfter, 1799500);
      expect(telemetry.batteryVoltageMvBefore, 4050);
      expect(telemetry.batteryVoltageMvAfter, 4045);
      expect(telemetry.batteryPluggedBefore, 2);
      expect(telemetry.batteryPluggedAfter, 2);
    });

    test('sets cpuTimeMs to null when missing or decreasing', () {
      const before = ValidationTelemetrySnapshot(cpuTimeMs: 200, rssBytes: 100);
      const decreased = ValidationTelemetrySnapshot(
        cpuTimeMs: 150,
        rssBytes: 120,
      );
      const missingCpu = ValidationTelemetrySnapshot(rssBytes: 120);

      expect(
        ValidationRunTelemetry.fromSnapshots(before, decreased)!.cpuTimeMs,
        isNull,
      );
      expect(
        ValidationRunTelemetry.fromSnapshots(before, missingCpu)!.cpuTimeMs,
        isNull,
      );
      expect(
        ValidationRunTelemetry.fromSnapshots(null, before)!.cpuTimeMs,
        isNull,
      );
    });
  });
}
