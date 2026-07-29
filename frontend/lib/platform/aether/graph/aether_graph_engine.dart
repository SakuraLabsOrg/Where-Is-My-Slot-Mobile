import 'dart:math' as math;
import '../contracts/platform_contracts.dart';
import '../models/digital_world_models.dart';

class AetherGraphEngine implements GraphEngineContract {
  @override
  List<SpatialNode> findShortestPath({
    required FacilityLevel level,
    required String startNodeId,
    required String targetNodeId,
  }) {
    final nodeMap = {for (var n in level.nodes) n.id: n};
    if (!nodeMap.containsKey(startNodeId) || !nodeMap.containsKey(targetNodeId)) {
      return [];
    }

    final openSet = <String>{startNodeId};
    final cameFrom = <String, String>{};

    final gScore = <String, double>{for (var n in level.nodes) n.id: double.infinity};
    gScore[startNodeId] = 0.0;

    final fScore = <String, double>{for (var n in level.nodes) n.id: double.infinity};
    final startNode = nodeMap[startNodeId]!;
    final targetNode = nodeMap[targetNodeId]!;
    fScore[startNodeId] = _heuristic(startNode, targetNode);

    final neighborsMap = <String, List<String>>{};
    for (var edge in level.edges) {
      neighborsMap.putIfAbsent(edge.fromId, () => []).add(edge.toId);
      if (!edge.isOneWay) {
        neighborsMap.putIfAbsent(edge.toId, () => []).add(edge.fromId);
      }
    }

    while (openSet.isNotEmpty) {
      String? current;
      double lowestF = double.infinity;
      for (var nodeId in openSet) {
        final score = fScore[nodeId] ?? double.infinity;
        if (score < lowestF) {
          lowestF = score;
          current = nodeId;
        }
      }

      if (current == null || current == targetNodeId) {
        return _reconstructPath(cameFrom, current ?? targetNodeId, nodeMap);
      }

      openSet.remove(current);
      final neighbors = neighborsMap[current] ?? [];
      final currentNode = nodeMap[current]!;

      for (var neighborId in neighbors) {
        final neighborNode = nodeMap[neighborId];
        if (neighborNode == null) continue;

        final tentativeG = (gScore[current] ?? double.infinity) + _distance(currentNode, neighborNode);
        if (tentativeG < (gScore[neighborId] ?? double.infinity)) {
          cameFrom[neighborId] = current;
          gScore[neighborId] = tentativeG;
          fScore[neighborId] = tentativeG + _heuristic(neighborNode, targetNode);
          openSet.add(neighborId);
        }
      }
    }

    return [];
  }

  double _heuristic(SpatialNode a, SpatialNode b) => _distance(a, b);

  double _distance(SpatialNode a, SpatialNode b) {
    return math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
  }

  List<SpatialNode> _reconstructPath(
    Map<String, String> cameFrom,
    String current,
    Map<String, SpatialNode> nodeMap,
  ) {
    final totalPath = <SpatialNode>[];
    if (nodeMap.containsKey(current)) {
      totalPath.add(nodeMap[current]!);
    }
    while (cameFrom.containsKey(current)) {
      current = cameFrom[current]!;
      if (nodeMap.containsKey(current)) {
        totalPath.insert(0, nodeMap[current]!);
      }
    }
    return totalPath;
  }
}
