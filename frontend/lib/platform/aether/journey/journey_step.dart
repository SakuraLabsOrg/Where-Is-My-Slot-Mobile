import 'package:equatable/equatable.dart';

enum JourneyStepType {
  gateway,
  route,
  transportHub,
  destination,
}

class JourneyStep extends Equatable {
  final String id;
  final String title;
  final String description;
  final JourneyStepType stepType;
  final String nodeId;
  final int estimatedSeconds;

  const JourneyStep({
    required this.id,
    required this.title,
    required this.description,
    required this.stepType,
    required this.nodeId,
    this.estimatedSeconds = 60,
  });

  @override
  List<Object?> get props => [id, title, description, stepType, nodeId, estimatedSeconds];
}

class JourneyPlan extends Equatable {
  final String id;
  final String startGatewayId;
  final String targetDestinationId;
  final List<JourneyStep> steps;
  final int totalEstimatedSeconds;

  const JourneyPlan({
    required this.id,
    required this.startGatewayId,
    required this.targetDestinationId,
    required this.steps,
    required this.totalEstimatedSeconds,
  });

  @override
  List<Object?> get props => [id, startGatewayId, targetDestinationId, steps, totalEstimatedSeconds];
}
