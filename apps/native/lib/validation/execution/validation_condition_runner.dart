import 'dart:typed_data';

import '../immutable_json.dart';
import '../models/experiment_plan.dart';
import '../models/validation_run_record.dart';

class ValidationRunRequest {
  ValidationRunRequest({
    required this.pairRunId,
    required this.repetition,
    required this.phase,
    required this.scenarioId,
    required this.caseId,
    required this.datasetId,
    required this.datasetVersionId,
    required this.datasetPartition,
    required this.datasetSha256,
    required Uint8List inputBytes,
    required this.inputSha256,
    required this.captureTrace,
  }) : inputBytes = Uint8List.fromList(inputBytes) {
    if (pairRunId.trim().isEmpty || repetition < 1) {
      throw const FormatException('Run identifiers must be valid.');
    }
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(datasetSha256) ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(inputSha256)) {
      throw const FormatException(
        'Run SHA-256 values must be lowercase digests.',
      );
    }
  }

  final String pairRunId;
  final int repetition;
  final ValidationPhase phase;
  final String scenarioId;
  final String caseId;
  final String datasetId;
  final String datasetVersionId;
  final String datasetPartition;
  final String datasetSha256;
  final Uint8List inputBytes;
  final String inputSha256;
  final bool captureTrace;
}

class ConditionRunResult {
  ConditionRunResult._({
    required this.outcome,
    required this.durationMicros,
    required this.modelVersionId,
    required this.modelSha256,
    required List<ValidationRunModelArtifact> modelArtifacts,
    required Map<String, Object?> normalizedOutput,
    required this.workflowVersionId,
    required this.workflowVersion,
    required this.errorCode,
    required this.errorMessage,
    required this.tracePersistenceFailed,
  }) : modelArtifacts = List.unmodifiable(modelArtifacts),
       normalizedOutput = freezeObjectMap(normalizedOutput);

  factory ConditionRunResult.success({
    required int durationMicros,
    required String modelVersionId,
    required String modelSha256,
    List<ValidationRunModelArtifact> modelArtifacts = const [],
    required Map<String, Object?> normalizedOutput,
    String? workflowVersionId,
    String? workflowVersion,
    bool tracePersistenceFailed = false,
  }) => ConditionRunResult._(
    outcome: ValidationRunOutcome.success,
    durationMicros: durationMicros,
    modelVersionId: modelVersionId,
    modelSha256: modelSha256,
    modelArtifacts: modelArtifacts,
    normalizedOutput: normalizedOutput,
    workflowVersionId: workflowVersionId,
    workflowVersion: workflowVersion,
    errorCode: null,
    errorMessage: null,
    tracePersistenceFailed: tracePersistenceFailed,
  );

  factory ConditionRunResult.failure({
    Map<String, Object?> partialOutput = const {},
    required int durationMicros,
    required String modelVersionId,
    required String modelSha256,
    List<ValidationRunModelArtifact> modelArtifacts = const [],
    required String errorCode,
    required String errorMessage,
    String? workflowVersionId,
    String? workflowVersion,
    bool tracePersistenceFailed = false,
  }) => ConditionRunResult._(
    outcome: ValidationRunOutcome.error,
    durationMicros: durationMicros,
    modelVersionId: modelVersionId,
    modelSha256: modelSha256,
    modelArtifacts: modelArtifacts,
    normalizedOutput: partialOutput,
    workflowVersionId: workflowVersionId,
    workflowVersion: workflowVersion,
    errorCode: errorCode,
    errorMessage: errorMessage,
    tracePersistenceFailed: tracePersistenceFailed,
  );

  factory ConditionRunResult.cancelled({
    required int durationMicros,
    required String modelVersionId,
    required String modelSha256,
    List<ValidationRunModelArtifact> modelArtifacts = const [],
    String? workflowVersionId,
    String? workflowVersion,
    bool tracePersistenceFailed = false,
  }) => ConditionRunResult._(
    outcome: ValidationRunOutcome.cancelled,
    durationMicros: durationMicros,
    modelVersionId: modelVersionId,
    modelSha256: modelSha256,
    modelArtifacts: modelArtifacts,
    normalizedOutput: const {},
    workflowVersionId: workflowVersionId,
    workflowVersion: workflowVersion,
    errorCode: 'cancelled',
    errorMessage: 'La ejecución fue cancelada.',
    tracePersistenceFailed: tracePersistenceFailed,
  );

  final ValidationRunOutcome outcome;
  final int durationMicros;
  final String modelVersionId;
  final String modelSha256;
  final List<ValidationRunModelArtifact> modelArtifacts;
  final Map<String, Object?> normalizedOutput;
  final String? workflowVersionId;
  final String? workflowVersion;
  final String? errorCode;
  final String? errorMessage;
  final bool tracePersistenceFailed;
}

abstract interface class ValidationConditionRunner {
  ValidationCondition get condition;

  Future<void> prepare();

  Future<ConditionRunResult> runCase(ValidationRunRequest request);

  Future<void> cancelActive();

  Future<void> close();
}

class ValidationExecutionException implements Exception {
  const ValidationExecutionException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'ValidationExecutionException($code)';
}

void validateRequestDataset(
  ValidationRunRequest request,
  ValidationResourceProfile profile,
) {
  if (request.datasetVersionId != profile.datasetVersionId ||
      request.datasetPartition != profile.datasetPartition ||
      request.datasetSha256 != profile.datasetSha256) {
    throw const ValidationExecutionException(
      'datasetProfileMismatch',
      'El lote usa un dataset distinto del perfil verificado.',
    );
  }
}

/// The fixed S2 control reads names and the cutoff only during preparation.
class S2Control {
  S2Control(
    this.classifier,
    this.detector,
    this.classification,
    this.detection,
    this.branches,
    this.threshold,
  );

  final ValidationModelRequirement classifier, detector;
  final ValidationOutputContract classification, detection;
  final Map<bool, ValidationOutputContract> branches;
  final double threshold;

  static S2Control? prepare(
    ValidationResourceProfile profile,
    List<Map> nodes,
  ) {
    if (profile.id != 'S2') return null;
    const mismatch = ValidationExecutionException(
      'imperativeControlMismatch',
      'El workflow no coincide con el control imperativo S2.',
    );
    final condition = nodes.where((n) => n['type'] == 'condition').singleOrNull;
    final threshold = condition?['threshold'];
    final models = {
      for (final m in profile.modelRequirements)
        m.modelOutputContract.resultType: m,
    };
    final classifier = models[ValidationResultType.classification];
    final detector = models[ValidationResultType.detection];
    if (profile.modelRequirements.length != 2 ||
        classifier == null ||
        detector == null ||
        condition == null ||
        condition['sourceNodeId'] != classifier.nodeId ||
        condition['label'] != 'sana' ||
        condition['operator'] != 'gte' ||
        threshold is! num ||
        !threshold.isFinite ||
        threshold < 0 ||
        threshold > 1) {
      throw mismatch;
    }

    final branches = <bool, ValidationOutputContract>{};
    final direct = <ValidationResultType, ValidationOutputContract>{};
    for (final contract in profile.outputContract) {
      final node = nodes.singleWhere(
        (n) => n['type'] == 'output' && n['name'] == contract.name,
      );
      final sources = node['sources'] as List? ?? [node];
      if (sources.isEmpty) throw mismatch;
      for (final source in sources) {
        final port = source['sourcePort'];
        if (contract.resultType == ValidationResultType.boolean) {
          if (source['sourceNodeId'] != condition['id'] ||
              !{'true', 'false'}.contains(port) ||
              branches.containsKey(port == 'true')) {
            throw mismatch;
          }
          branches[port == 'true'] = contract;
        } else {
          if (port != 'result' ||
              source['sourceNodeId'] != models[contract.resultType]?.nodeId ||
              direct.containsKey(contract.resultType)) {
            throw mismatch;
          }
          direct[contract.resultType] = contract;
        }
      }
    }
    if (branches.length != 2 || direct.length != 2) throw mismatch;
    return S2Control(
      classifier,
      detector,
      direct[ValidationResultType.classification]!,
      direct[ValidationResultType.detection]!,
      branches,
      threshold.toDouble(),
    );
  }
}
