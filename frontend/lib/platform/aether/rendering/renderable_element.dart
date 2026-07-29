import 'package:flutter/material.dart';

abstract class RenderableElement {
  final String id;

  const RenderableElement({required this.id});
}

class RoadElement extends RenderableElement {
  final Offset start;
  final Offset end;
  final double width;
  final bool isOneWay;
  final String label;

  const RoadElement({
    required super.id,
    required this.start,
    required this.end,
    this.width = 32.0,
    this.isOneWay = true,
    this.label = '',
  });
}

class PolygonElement extends RenderableElement {
  final List<Offset> points;
  final Color fillColor;
  final Color borderColor;
  final String label;

  const PolygonElement({
    required super.id,
    required this.points,
    required this.fillColor,
    required this.borderColor,
    this.label = '',
  });
}

class MarkerElement extends RenderableElement {
  final Offset position;
  final IconData icon;
  final Color color;
  final String label;

  const MarkerElement({
    required super.id,
    required this.position,
    required this.icon,
    required this.color,
    required this.label,
  });
}

class PathElement extends RenderableElement {
  final List<Offset> waypoints;
  final Color strokeColor;
  final double strokeWidth;
  final bool isDashed;

  const PathElement({
    required super.id,
    required this.waypoints,
    required this.strokeColor,
    this.strokeWidth = 3.5,
    this.isDashed = false,
  });
}

class ArrowElement extends RenderableElement {
  final Offset position;
  final double angle; // radians
  final Color color;

  const ArrowElement({
    required super.id,
    required this.position,
    required this.angle,
    required this.color,
  });
}
