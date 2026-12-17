import 'dart:io';

import 'package:flutter/services.dart';

import 'models/validation_run_telemetry.dart';

abstract interface class ValidationTelemetrySampler {
  Future<ValidationTelemetrySnapshot?> sample();
}

class PlatformValidationTelemetrySampler
    implements ValidationTelemetrySampler {
  const PlatformValidationTelemetrySampler({
    MethodChannel channel = _defaultChannel,
  }) : _channel = channel;

  static const _defaultChannel = MethodChannel('ayni_validation/telemetry');

  final MethodChannel _channel;

  @override
  Future<ValidationTelemetrySnapshot?> sample() async {
    int? rssBytes;
    int? processPeakRssBytes;
    try {
      rssBytes = ProcessInfo.currentRss;
      processPeakRssBytes = ProcessInfo.maxRss;
    } on Object {
      rssBytes = null;
      processPeakRssBytes = null;
    }

    Map<String, Object?>? platformSample;
    try {
      platformSample = await _channel.invokeMapMethod<String, Object?>(
        'sample',
      );
    } on Object {
      platformSample = null;
    }

    return ValidationTelemetrySnapshot(
      cpuTimeMs: _asInt(platformSample?['cpuTimeMs']),
      rssBytes: rssBytes,
      processPeakRssBytes: processPeakRssBytes,
      nativeHeapBytes: _asInt(platformSample?['nativeHeapBytes']),
      thermalStatus: _asInt(platformSample?['thermalStatus']),
      batteryTempTenthsC: _asInt(platformSample?['batteryTempTenthsC']),
      batteryChargeMicroAh: _asInt(platformSample?['batteryChargeMicroAh']),
      batteryVoltageMv: _asInt(platformSample?['batteryVoltageMv']),
      batteryPlugged: _asInt(platformSample?['batteryPlugged']),
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }
}

class DisabledValidationTelemetrySampler
    implements ValidationTelemetrySampler {
  const DisabledValidationTelemetrySampler();

  @override
  Future<ValidationTelemetrySnapshot?> sample() async => null;
}
