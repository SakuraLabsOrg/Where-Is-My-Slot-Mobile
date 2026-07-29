import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum SpatialNodeType {
  gateway,
  waypoint,
  destination,
  connector,
  transportHub,
  servicePoint,
  parkingAsset,
  emergencyPoint,
  landmark,
}

class SpatialNode extends Equatable {
  final String id;
  final double x;
  final double y;
  final SpatialNodeType type;
  final String name;
  final List<String> connectedIds;
  final Map<String, dynamic> properties;

  const SpatialNode({
    required this.id,
    required this.x,
    required this.y,
    required this.type,
    required this.name,
    this.connectedIds = const [],
    this.properties = const {},
  });

  @override
  List<Object?> get props => [id, x, y, type, name, connectedIds, properties];
}

class SpatialEdge extends Equatable {
  final String fromId;
  final String toId;
  final double weight;
  final bool isOneWay;

  const SpatialEdge({
    required this.fromId,
    required this.toId,
    this.weight = 1.0,
    this.isOneWay = false,
  });

  @override
  List<Object?> get props => [fromId, toId, weight, isOneWay];
}

class SpatialRegion extends Equatable {
  final String id;
  final String name;
  final String type; // e.g. "parkingZone", "foodCourt", "cinemaZone"
  final List<Offset> polygon;
  final List<String> nodeIds;

  const SpatialRegion({
    required this.id,
    required this.name,
    required this.type,
    this.polygon = const [],
    this.nodeIds = const [],
  });

  @override
  List<Object?> get props => [id, name, type, polygon, nodeIds];
}

class FacilityLevel extends Equatable {
  final String id;
  final String name;
  final int levelOrder;
  final List<SpatialRegion> regions;
  final List<SpatialNode> nodes;
  final List<SpatialEdge> edges;

  const FacilityLevel({
    required this.id,
    required this.name,
    required this.levelOrder,
    this.regions = const [],
    this.nodes = const [],
    this.edges = const [],
  });

  @override
  List<Object?> get props => [id, name, levelOrder, regions, nodes, edges];
}

class FacilityModel extends Equatable {
  final String id;
  final String name;
  final List<FacilityLevel> levels;
  final List<SpatialNode> gateways;

  const FacilityModel({
    required this.id,
    required this.name,
    required this.levels,
    this.gateways = const [],
  });

  @override
  List<Object?> get props => [id, name, levels, gateways];
}

class DigitalWorld extends Equatable {
  final String id;
  final String name;
  final String worldType; // e.g. "shoppingMall", "airport", "hospital", "campus"
  final List<FacilityModel> facilities;

  const DigitalWorld({
    required this.id,
    required this.name,
    required this.worldType,
    required this.facilities,
  });

  @override
  List<Object?> get props => [id, name, worldType, facilities];
}
