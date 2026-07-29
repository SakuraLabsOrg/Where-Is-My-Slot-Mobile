import '../contracts/platform_contracts.dart';
import '../models/digital_world_models.dart';
import 'journey_step.dart';

class AetherJourneyEngine implements JourneyEngineContract {
  @override
  JourneyPlan planJourney({
    required DigitalWorld digitalWorld,
    required String startGatewayId,
    required String targetDestinationId,
  }) {
    final steps = <JourneyStep>[
      JourneyStep(
        id: 'step-1',
        title: 'Enter via Optimal Gateway',
        description: 'Drive vehicle through Gateway ($startGatewayId)',
        stepType: JourneyStepType.gateway,
        nodeId: startGatewayId,
        estimatedSeconds: 60,
      ),
      const JourneyStep(
        id: 'step-2',
        title: 'Follow Main Corridor',
        description: 'Proceed along marked directional lane towards zone',
        stepType: JourneyStepType.route,
        nodeId: 'lane-node',
        estimatedSeconds: 120,
      ),
      JourneyStep(
        id: 'step-3',
        title: 'Arrive at Target Asset',
        description: 'Secure vehicle in designated asset space',
        stepType: JourneyStepType.destination,
        nodeId: targetDestinationId,
        estimatedSeconds: 30,
      ),
      const JourneyStep(
        id: 'step-4',
        title: 'Walk to Transport Hub',
        description: 'Proceed 30m West to Elevator / Escalator Hub',
        stepType: JourneyStepType.transportHub,
        nodeId: 'lift-hub',
        estimatedSeconds: 45,
      ),
    ];

    return JourneyPlan(
      id: 'jp-${DateTime.now().millisecondsSinceEpoch}',
      startGatewayId: startGatewayId,
      targetDestinationId: targetDestinationId,
      steps: steps,
      totalEstimatedSeconds: 255,
    );
  }

  @override
  JourneyPlan planReturnJourney({
    required DigitalWorld digitalWorld,
    required String currentDestinationId,
    required String targetAssetId,
  }) {
    final steps = <JourneyStep>[
      JourneyStep(
        id: 'ret-1',
        title: 'Start at Current Location',
        description: 'Depart from $currentDestinationId towards transport hub',
        stepType: JourneyStepType.destination,
        nodeId: currentDestinationId,
        estimatedSeconds: 45,
      ),
      const JourneyStep(
        id: 'ret-2',
        title: 'Take Elevator / Stairwell',
        description: 'Descend to parking level via Lift A',
        stepType: JourneyStepType.transportHub,
        nodeId: 'lift-hub',
        estimatedSeconds: 60,
      ),
      JourneyStep(
        id: 'ret-3',
        title: 'Arrive at Vehicle Asset',
        description: 'Walk 25m along aisle to Asset $targetAssetId',
        stepType: JourneyStepType.route,
        nodeId: targetAssetId,
        estimatedSeconds: 30,
      ),
    ];

    return JourneyPlan(
      id: 'jp-ret-${DateTime.now().millisecondsSinceEpoch}',
      startGatewayId: currentDestinationId,
      targetDestinationId: targetAssetId,
      steps: steps,
      totalEstimatedSeconds: 135,
    );
  }
}
