import 'dart:math' as math;

class ValidationTelemetrySnapshot {
  const ValidationTelemetrySnapshot({
    this.cpuTimeMs,
    this.rssBytes,
    this.processPeakRssBytes,
    this.nativeHeapBytes,
    this.thermalStatus,
    this.batteryTempTenthsC,
    this.batteryChargeMicroAh,
    this.batteryVoltageMv,
    this.batteryPlugged,
  });

  final int? cpuTimeMs;
  final int? rssBytes;

  /// Cumulative OS process high-water mark (`ProcessInfo.maxRss`), not attempt-local.
  final int? processPeakRssBytes;
  final int? nativeHeapBytes;
  final int? thermalStatus;
  final int? batteryTempTenthsC;
  final int? batteryChargeMicroAh;
  final int? batteryVoltageMv;
  final int? batteryPlugged;
}

class ValidationRunTelemetry {
  ValidationRunTelemetry({
    this.cpuTimeMs,
    this.rssBytesBefore,
    this.rssBytesAfter,
    this.processPeakRssBytes,
    this.nativeHeapBytesBefore,
    this.nativeHeapBytesAfter,
    this.thermalStatusBefore,
    this.thermalStatusAfter,
    this.batteryTempTenthsCBefore,
    this.batteryTempTenthsCAfter,
    this.batteryChargeMicroAhBefore,
    this.batteryChargeMicroAhAfter,
    this.batteryVoltageMvBefore,
    this.batteryVoltageMvAfter,
    this.batteryPluggedBefore,
    this.batteryPluggedAfter,
  }) {
    _requireNonNegative(cpuTimeMs, 'cpuTimeMs');
    _requireNonNegative(rssBytesBefore, 'rssBytesBefore');
    _requireNonNegative(rssBytesAfter, 'rssBytesAfter');
    _requireNonNegative(processPeakRssBytes, 'processPeakRssBytes');
    _requireNonNegative(nativeHeapBytesBefore, 'nativeHeapBytesBefore');
    _requireNonNegative(nativeHeapBytesAfter, 'nativeHeapBytesAfter');
    _requireNonNegative(thermalStatusBefore, 'thermalStatusBefore');
    _requireNonNegative(thermalStatusAfter, 'thermalStatusAfter');
    _requireNonNegative(
      batteryChargeMicroAhBefore,
      'batteryChargeMicroAhBefore',
    );
    _requireNonNegative(
      batteryChargeMicroAhAfter,
      'batteryChargeMicroAhAfter',
    );
    _requireNonNegative(batteryVoltageMvBefore, 'batteryVoltageMvBefore');
    _requireNonNegative(batteryVoltageMvAfter, 'batteryVoltageMvAfter');
    _requireNonNegative(batteryPluggedBefore, 'batteryPluggedBefore');
    _requireNonNegative(batteryPluggedAfter, 'batteryPluggedAfter');
  }

  static ValidationRunTelemetry? fromSnapshots(
    ValidationTelemetrySnapshot? before,
    ValidationTelemetrySnapshot? after,
  ) {
    if (before == null && after == null) return null;
    final cpuTimeMs =
        after?.cpuTimeMs != null &&
            before?.cpuTimeMs != null &&
            after!.cpuTimeMs! >= before!.cpuTimeMs!
        ? after.cpuTimeMs! - before.cpuTimeMs!
        : null;
    final processPeakRssBytes = switch ((
      before?.processPeakRssBytes,
      after?.processPeakRssBytes,
    )) {
      (final int b, final int a) => math.max(b, a),
      (final int b, null) => b,
      (null, final int a) => a,
      (null, null) => null,
    };
    return ValidationRunTelemetry(
      cpuTimeMs: cpuTimeMs,
      rssBytesBefore: before?.rssBytes,
      rssBytesAfter: after?.rssBytes,
      processPeakRssBytes: processPeakRssBytes,
      nativeHeapBytesBefore: before?.nativeHeapBytes,
      nativeHeapBytesAfter: after?.nativeHeapBytes,
      thermalStatusBefore: before?.thermalStatus,
      thermalStatusAfter: after?.thermalStatus,
      batteryTempTenthsCBefore: before?.batteryTempTenthsC,
      batteryTempTenthsCAfter: after?.batteryTempTenthsC,
      batteryChargeMicroAhBefore: before?.batteryChargeMicroAh,
      batteryChargeMicroAhAfter: after?.batteryChargeMicroAh,
      batteryVoltageMvBefore: before?.batteryVoltageMv,
      batteryVoltageMvAfter: after?.batteryVoltageMv,
      batteryPluggedBefore: before?.batteryPlugged,
      batteryPluggedAfter: after?.batteryPlugged,
    );
  }

  final int? cpuTimeMs;
  final int? rssBytesBefore;
  final int? rssBytesAfter;

  /// Cumulative OS process high-water mark (`ProcessInfo.maxRss`), not attempt-local.
  final int? processPeakRssBytes;
  final int? nativeHeapBytesBefore;
  final int? nativeHeapBytesAfter;
  final int? thermalStatusBefore;
  final int? thermalStatusAfter;
  final int? batteryTempTenthsCBefore;
  final int? batteryTempTenthsCAfter;
  final int? batteryChargeMicroAhBefore;
  final int? batteryChargeMicroAhAfter;
  final int? batteryVoltageMvBefore;
  final int? batteryVoltageMvAfter;
  final int? batteryPluggedBefore;
  final int? batteryPluggedAfter;

  static const _allowedKeys = {
    'cpuTimeMs',
    'rssBytesBefore',
    'rssBytesAfter',
    'processPeakRssBytes',
    'maxRssBytes',
    'nativeHeapBytesBefore',
    'nativeHeapBytesAfter',
    'thermalStatusBefore',
    'thermalStatusAfter',
    'batteryTempTenthsCBefore',
    'batteryTempTenthsCAfter',
    'batteryChargeMicroAhBefore',
    'batteryChargeMicroAhAfter',
    'batteryVoltageMvBefore',
    'batteryVoltageMvAfter',
    'batteryPluggedBefore',
    'batteryPluggedAfter',
  };

  Map<String, Object?> toJson() => {
    if (cpuTimeMs != null) 'cpuTimeMs': cpuTimeMs,
    if (rssBytesBefore != null) 'rssBytesBefore': rssBytesBefore,
    if (rssBytesAfter != null) 'rssBytesAfter': rssBytesAfter,
    if (processPeakRssBytes != null)
      'processPeakRssBytes': processPeakRssBytes,
    if (nativeHeapBytesBefore != null)
      'nativeHeapBytesBefore': nativeHeapBytesBefore,
    if (nativeHeapBytesAfter != null)
      'nativeHeapBytesAfter': nativeHeapBytesAfter,
    if (thermalStatusBefore != null) 'thermalStatusBefore': thermalStatusBefore,
    if (thermalStatusAfter != null) 'thermalStatusAfter': thermalStatusAfter,
    if (batteryTempTenthsCBefore != null)
      'batteryTempTenthsCBefore': batteryTempTenthsCBefore,
    if (batteryTempTenthsCAfter != null)
      'batteryTempTenthsCAfter': batteryTempTenthsCAfter,
    if (batteryChargeMicroAhBefore != null)
      'batteryChargeMicroAhBefore': batteryChargeMicroAhBefore,
    if (batteryChargeMicroAhAfter != null)
      'batteryChargeMicroAhAfter': batteryChargeMicroAhAfter,
    if (batteryVoltageMvBefore != null)
      'batteryVoltageMvBefore': batteryVoltageMvBefore,
    if (batteryVoltageMvAfter != null)
      'batteryVoltageMvAfter': batteryVoltageMvAfter,
    if (batteryPluggedBefore != null)
      'batteryPluggedBefore': batteryPluggedBefore,
    if (batteryPluggedAfter != null) 'batteryPluggedAfter': batteryPluggedAfter,
  };

  factory ValidationRunTelemetry.fromJson(Map<String, Object?> json) {
    if (json.keys.toSet().difference(_allowedKeys).isNotEmpty) {
      throw const FormatException('Telemetry has unknown fields.');
    }
    return ValidationRunTelemetry(
      cpuTimeMs: _optionalInt(json, 'cpuTimeMs'),
      rssBytesBefore: _optionalInt(json, 'rssBytesBefore'),
      rssBytesAfter: _optionalInt(json, 'rssBytesAfter'),
      processPeakRssBytes:
          _optionalInt(json, 'processPeakRssBytes') ??
          _optionalInt(json, 'maxRssBytes'),
      nativeHeapBytesBefore: _optionalInt(json, 'nativeHeapBytesBefore'),
      nativeHeapBytesAfter: _optionalInt(json, 'nativeHeapBytesAfter'),
      thermalStatusBefore: _optionalInt(json, 'thermalStatusBefore'),
      thermalStatusAfter: _optionalInt(json, 'thermalStatusAfter'),
      batteryTempTenthsCBefore: _optionalInt(json, 'batteryTempTenthsCBefore'),
      batteryTempTenthsCAfter: _optionalInt(json, 'batteryTempTenthsCAfter'),
      batteryChargeMicroAhBefore: _optionalInt(
        json,
        'batteryChargeMicroAhBefore',
      ),
      batteryChargeMicroAhAfter: _optionalInt(
        json,
        'batteryChargeMicroAhAfter',
      ),
      batteryVoltageMvBefore: _optionalInt(json, 'batteryVoltageMvBefore'),
      batteryVoltageMvAfter: _optionalInt(json, 'batteryVoltageMvAfter'),
      batteryPluggedBefore: _optionalInt(json, 'batteryPluggedBefore'),
      batteryPluggedAfter: _optionalInt(json, 'batteryPluggedAfter'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ValidationRunTelemetry &&
      other.cpuTimeMs == cpuTimeMs &&
      other.rssBytesBefore == rssBytesBefore &&
      other.rssBytesAfter == rssBytesAfter &&
      other.processPeakRssBytes == processPeakRssBytes &&
      other.nativeHeapBytesBefore == nativeHeapBytesBefore &&
      other.nativeHeapBytesAfter == nativeHeapBytesAfter &&
      other.thermalStatusBefore == thermalStatusBefore &&
      other.thermalStatusAfter == thermalStatusAfter &&
      other.batteryTempTenthsCBefore == batteryTempTenthsCBefore &&
      other.batteryTempTenthsCAfter == batteryTempTenthsCAfter &&
      other.batteryChargeMicroAhBefore == batteryChargeMicroAhBefore &&
      other.batteryChargeMicroAhAfter == batteryChargeMicroAhAfter &&
      other.batteryVoltageMvBefore == batteryVoltageMvBefore &&
      other.batteryVoltageMvAfter == batteryVoltageMvAfter &&
      other.batteryPluggedBefore == batteryPluggedBefore &&
      other.batteryPluggedAfter == batteryPluggedAfter;

  @override
  int get hashCode => Object.hash(
    cpuTimeMs,
    rssBytesBefore,
    rssBytesAfter,
    processPeakRssBytes,
    nativeHeapBytesBefore,
    nativeHeapBytesAfter,
    thermalStatusBefore,
    thermalStatusAfter,
    batteryTempTenthsCBefore,
    batteryTempTenthsCAfter,
    batteryChargeMicroAhBefore,
    batteryChargeMicroAhAfter,
    batteryVoltageMvBefore,
    batteryVoltageMvAfter,
    batteryPluggedBefore,
    batteryPluggedAfter,
  );
}

int? _optionalInt(Map<String, Object?> json, String key) {
  if (!json.containsKey(key)) return null;
  final value = json[key];
  if (value is! int) throw FormatException('$key must be an integer.');
  return value;
}

void _requireNonNegative(int? value, String name) {
  if (value != null && value < 0) {
    throw FormatException('$name cannot be negative.');
  }
}
