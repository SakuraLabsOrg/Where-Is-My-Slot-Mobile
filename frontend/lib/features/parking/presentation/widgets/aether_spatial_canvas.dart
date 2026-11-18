import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../platform/aether/rendering/renderable_element.dart';
import '../../domain/entities/parking_entity.dart';
import '../../data/adapters/parking_facility_adapter.dart';

/// AetherSpatialCanvas — Real GIS-style parking floor plan renderer.
/// Layout: sections render in 2-column pairs (side by side) for real garage look.
/// Embedded card: only fullscreen button. Full screen: zoom in/out/reset controls.
class AetherSpatialCanvas extends StatefulWidget {
  final ParkingFloorEntity floor;
  final int floorIndex;
  final Function(ParkingSlotEntity)? onSlotTapped;
  final bool isFullScreen;

  const AetherSpatialCanvas({
    super.key,
    required this.floor,
    this.floorIndex = 0,
    this.onSlotTapped,
    this.isFullScreen = false,
  });

  static void openFullScreen(
    BuildContext context, {
    required ParkingFloorEntity floor,
    required int floorIndex,
    Function(ParkingSlotEntity)? onSlotTapped,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _FullScreenSpatialScreen(
          floor: floor,
          floorIndex: floorIndex,
          onSlotTapped: onSlotTapped,
        ),
      ),
    );
  }

  @override
  State<AetherSpatialCanvas> createState() => _AetherSpatialCanvasState();
}

class _AetherSpatialCanvasState extends State<AetherSpatialCanvas> {
  final TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    // Start slightly zoomed out so wide 2-col layout is visible
    if (widget.isFullScreen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _transformationController.value = Matrix4.diagonal3Values(0.65, 0.65, 1.0);
      });
    }
  }

  void _zoomIn() {
    final current = _transformationController.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    final newScale = (currentScale * 1.3).clamp(0.3, 4.0);
    _transformationController.value = Matrix4.diagonal3Values(newScale, newScale, 1.0);
  }

  void _zoomOut() {
    final current = _transformationController.value.clone();
    final currentScale = current.getMaxScaleOnAxis();
    final newScale = (currentScale / 1.3).clamp(0.3, 4.0);
    _transformationController.value = Matrix4.diagonal3Values(newScale, newScale, 1.0);
  }

  void _resetZoom() {
    _transformationController.value =
        widget.isFullScreen ? Matrix4.diagonal3Values(0.65, 0.65, 1.0) : Matrix4.identity();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elements = ParkingFacilityAdapter.toRenderableElements(
        widget.floor, widget.floorIndex, isDark);

    return Container(
      height: widget.isFullScreen ? double.infinity : 320,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // ── Infinite pan+zoom canvas ─────────────────────────────────────
            InteractiveViewer(
              transformationController: _transformationController,
              boundaryMargin: const EdgeInsets.all(80),
              minScale: 0.25,
              maxScale: 4.0,
              constrained: false,
              child: SizedBox(
                // Fixed computed width → gives Row/Expanded bounded constraints
                // even though InteractiveViewer passes unconstrained width.
                width: _computeCanvasWidth(widget.floor),
                child: _SpatialFloorPlanWidget(
                  floor: widget.floor,
                  elements: elements,
                  isDark: isDark,
                  onSlotTapped: widget.onSlotTapped,
                ),
              ),
            ),


            // ── Fullscreen button (only in embedded card) ────────────────────
            if (!widget.isFullScreen)
              Positioned(
                top: 10,
                right: 10,
                child: _buildIconButton(
                  Icons.open_in_full_rounded,
                  () => AetherSpatialCanvas.openFullScreen(
                    context,
                    floor: widget.floor,
                    floorIndex: widget.floorIndex,
                    onSlotTapped: widget.onSlotTapped,
                  ),
                  isDark,
                  accent: true,
                ),
              ),

            // ── Zoom controls (only in fullscreen) ──────────────────────────
            if (widget.isFullScreen)
              Positioned(
                right: 12,
                bottom: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIconButton(Icons.add_rounded, _zoomIn, isDark),
                    const SizedBox(height: 6),
                    _buildIconButton(Icons.remove_rounded, _zoomOut, isDark),
                    const SizedBox(height: 6),
                    _buildIconButton(Icons.center_focus_strong_rounded, _resetZoom, isDark),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap, bool isDark,
      {bool accent = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border:
              Border.all(color: isDark ? Colors.white24 : Colors.black12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Icon(
          icon,
          size: 16,
          color: accent
              ? AppColors.accentYellow
              : (isDark ? Colors.white : AppColors.primaryText),
        ),
      ),
    );
  }
}

// Compute a finite canvas width so Row/Expanded inside the unconstrained
// InteractiveViewer always receive bounded constraints and don't crash.
double _computeCanvasWidth(ParkingFloorEntity floor) {
  int maxCols = 6;
  for (final sec in floor.sections) {
    for (final slot in sec.slots) {
      if (slot.colIndex + 1 > maxCols) maxCols = slot.colIndex + 1;
    }
  }
  const slotWidth = 42.0;
  const slotGap = 3.0;
  const dividerWidth = 24.0;
  const outerPadding = 28.0;
  final laneWidth = maxCols * (slotWidth + slotGap);
  final hasTwoColumns = floor.sections.length > 1;
  return hasTwoColumns
      ? laneWidth * 2 + dividerWidth + outerPadding
      : laneWidth + outerPadding;
}


// Spatial Floor Plan — 2-column paired lane layout
// Each pair of sections renders side-by-side (left lane | right lane)
// ─────────────────────────────────────────────────────────────────────────────
class _SpatialFloorPlanWidget extends StatelessWidget {
  final ParkingFloorEntity floor;
  final List<RenderableElement> elements;
  final bool isDark;
  final Function(ParkingSlotEntity)? onSlotTapped;

  const _SpatialFloorPlanWidget({
    required this.floor,
    required this.elements,
    required this.isDark,
    this.onSlotTapped,
  });

  @override
  Widget build(BuildContext context) {
    final firstMarker = elements.whereType<MarkerElement>().firstOrNull;
    final secondMarker = elements.whereType<MarkerElement>().skip(1).firstOrNull;
    final road = elements.whereType<RoadElement>().firstOrNull;

    final laneColor = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.03);
    final laneBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final sections = floor.sections;

    // Build section pairs for 2-column layout
    final List<Widget> rows = [];

    // Entry header
    rows.add(_buildFloorHeader(firstMarker, secondMarker, road, laneColor, laneBorderColor));
    rows.add(const SizedBox(height: 10));

    // Group sections into pairs → render side by side
    for (int i = 0; i < sections.length; i += 2) {
      final left = sections[i];
      final right = i + 1 < sections.length ? sections[i + 1] : null;

      rows.add(
        _buildSectionPairRow(
          left: left,
          right: right,
          leftIdx: i,
          rightIdx: i + 1,
          laneColor: laneColor,
          laneBorderColor: laneBorderColor,
        ),
      );

      if (i + 2 < sections.length) {
        rows.add(_buildHorizontalSeparator(laneColor, laneBorderColor));
      }
    }

    rows.add(const SizedBox(height: 8));
    rows.add(_buildTrafficLane(
      '← EXIT LANE — ONE WAY →',
      AppColors.errorRed,
      laneColor,
      laneBorderColor,
    ));

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: rows,
      ),
    );
  }

  Widget _buildFloorHeader(
    MarkerElement? first,
    MarkerElement? second,
    RoadElement? road,
    Color laneColor,
    Color laneBorderColor,
  ) {
    // Use real gate data from entity if available, else fall back to adapter markers
    final entryLabel = floor.entryGateLabel ?? first?.label ?? 'ENTRY';
    final exitLabel = floor.exitGateLabel ?? second?.label ?? 'EXIT';
    final entryDir = floor.entryGateDirection;
    final exitDir = floor.exitGateDirection;

    return Column(
      children: [
        Row(
          children: [
            Flexible(
              child: _buildGateBadge(
                entryLabel, entryDir, AppColors.accentGreen,
                Icons.login_rounded,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  floor.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ),
            ),
            Flexible(
              child: _buildGateBadge(
                exitLabel, exitDir, AppColors.errorRed,
                Icons.logout_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildTrafficLane(
          road?.label ?? 'ENTRY CORRIDOR →',
          AppColors.accentGreen,
          laneColor,
          laneBorderColor,
        ),
      ],
    );
  }

  Widget _buildGateBadge(String label, GateDirection? dir, Color color, IconData icon) {
    final dirLabel = dir != null ? ' • ${_dirLabel(dir)}' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(
                '$label$dirLabel',
                style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _dirLabel(GateDirection d) {
    switch (d) {
      case GateDirection.north: return 'NORTH ↑';
      case GateDirection.south: return 'SOUTH ↓';
      case GateDirection.east:  return 'EAST →';
      case GateDirection.west:  return 'WEST ←';
    }
  }

  /// Renders two lane blocks side by side:
  /// [Lane A: top-bays | drive-lane | bottom-bays]  |  [Lane B: top-bays | drive-lane | bottom-bays]
  Widget _buildSectionPairRow({
    required ParkingSectionEntity left,
    ParkingSectionEntity? right,
    required int leftIdx,
    required int rightIdx,
    required Color laneColor,
    required Color laneBorderColor,
  }) {
    final leftWidget = _buildSingleLaneBlock(left, leftIdx, laneColor, laneBorderColor);

    if (right == null) {
      return leftWidget;
    }

    final rightWidget = _buildSingleLaneBlock(right, rightIdx, laneColor, laneBorderColor);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: leftWidget),
          // Center divider wall between the two lane blocks
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Container(
              width: 6,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Expanded(child: rightWidget),
        ],
      ),
    );
  }

  /// One lane block: section label + top bays + drive lane + bottom bays
  Widget _buildSingleLaneBlock(
    ParkingSectionEntity section,
    int sectionIdx,
    Color laneColor,
    Color laneBorderColor,
  ) {
    final slots = section.slots;
    final sectionColor = _sectionColor(sectionIdx);

    // Split by rowIndex: even row = top side, odd row = bottom side
    final topSlots = slots.where((s) => s.rowIndex == 0).toList()
      ..sort((a, b) => a.colIndex.compareTo(b.colIndex));
    final bottomSlots = slots.where((s) => s.rowIndex == 1).toList()
      ..sort((a, b) => a.colIndex.compareTo(b.colIndex));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            children: [
              Container(
                  width: 7, height: 7,
                  decoration: BoxDecoration(color: sectionColor, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  section.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: sectionColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        // Top bay row (facing down into drive lane)
        _buildBayRow(topSlots, isTop: true),
        const SizedBox(height: 3),
        // Drive lane
        _buildTrafficLane(
          'LANE ${String.fromCharCode(65 + sectionIdx)}',
          sectionColor,
          laneColor,
          laneBorderColor,
        ),
        const SizedBox(height: 3),
        // Bottom bay row (facing up into drive lane)
        _buildBayRow(bottomSlots, isTop: false),
      ],
    );
  }

  /// A horizontal row of parking bay cards.
  Widget _buildBayRow(List<ParkingSlotEntity> slots, {required bool isTop}) {
    if (slots.isEmpty) return const SizedBox(height: 4);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: slots
          .map((s) => Padding(
                padding: const EdgeInsets.only(right: 3),
                child: _buildSlotCard(s, isTop: isTop),
              ))
          .toList(),
    );
  }

  Widget _buildSlotCard(ParkingSlotEntity slot, {required bool isTop}) {
    final borderColor = _slotBorderColor(slot.state, slot.vehicleType);
    final isAvailable = slot.state == ParkingSlotState.available;

    return GestureDetector(
      onTap: () => onSlotTapped?.call(slot),
      child: Container(
        width: 42,
        height: 48,
        decoration: BoxDecoration(
          color: isAvailable
              ? borderColor.withValues(alpha: 0.12)
              : isDark
                  ? Colors.white.withValues(alpha: 0.04)
                  : Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isTop ? 2 : 8),
            topRight: Radius.circular(isTop ? 2 : 8),
            bottomLeft: Radius.circular(isTop ? 8 : 2),
            bottomRight: Radius.circular(isTop ? 8 : 2),
          ),
          // Border.all keeps all sides the same color — required when borderRadius is set.
          // The asymmetric borderRadius already conveys the bay orientation visually.
          border: Border.all(
            color: borderColor.withValues(alpha: isAvailable ? 0.85 : 0.25),
            width: isAvailable ? 1.4 : 0.6,
          ),

        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _vehicleIcon(slot.vehicleType),
              size: 13,
              color: isAvailable
                  ? borderColor
                  : (isDark ? Colors.white.withValues(alpha: 0.18) : Colors.black26),
            ),
            const SizedBox(height: 1),
            Text(
              slot.slotNumber,
              style: TextStyle(
                fontSize: 7.5,
                fontWeight: FontWeight.w800,
                color: isAvailable
                    ? (isDark ? AppColors.darkPrimaryText : AppColors.primaryText)
                    : (isDark ? Colors.white24 : Colors.black26),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// A drive lane row with direction arrows.
  Widget _buildTrafficLane(
    String label,
    Color accent,
    Color laneColor,
    Color laneBorderColor,
  ) {
    return Container(
      height: 24,
      decoration: BoxDecoration(
        color: laneColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.symmetric(
          horizontal: BorderSide(color: laneBorderColor, width: 0.7),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_rounded, size: 10, color: accent),
          const SizedBox(width: 4),
          // Flexible instead of Expanded — safe inside both bounded & unbounded parents
          Flexible(
            fit: FlexFit.loose,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 7.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Icon(Icons.arrow_forward_rounded, size: 10, color: accent),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  /// A thin horizontal divider between section-pair rows (represents a cross-aisle).
  Widget _buildHorizontalSeparator(Color laneColor, Color laneBorderColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 20,
        decoration: BoxDecoration(
          color: laneColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.symmetric(
            horizontal: BorderSide(color: laneBorderColor, width: 0.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.compare_arrows_rounded, size: 11,
                color: isDark ? Colors.white24 : Colors.black26),
            const SizedBox(width: 5),
            Text(
              'CROSS AISLE',
              style: TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                color: isDark ? Colors.white24 : Colors.black26,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 100),
            child: Text(
              label,
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _sectionColor(int idx) {
    const colors = [
      AppColors.accentGreen,
      AppColors.primary,
      AppColors.accentYellow,
      Color(0xFF06B6D4),
      Color(0xFFF97316),
      Color(0xFFEC4899),
    ];
    return colors[idx % colors.length];
  }

  Color _slotBorderColor(ParkingSlotState state, ParkingVehicleType type) {
    if (type == ParkingVehicleType.vip) return AppColors.primary;
    if (type == ParkingVehicleType.ev) return const Color(0xFF06B6D4);
    if (type == ParkingVehicleType.handicap) return const Color(0xFF3B82F6);
    if (type == ParkingVehicleType.bike) return const Color(0xFFF97316);
    switch (state) {
      case ParkingSlotState.available:
        return AppColors.accentGreen;
      case ParkingSlotState.reserved:
        return AppColors.accentYellow;
      case ParkingSlotState.occupied:
        return Colors.grey.shade600;
      case ParkingSlotState.maintenance:
        return AppColors.errorRed;
    }
  }

  IconData _vehicleIcon(ParkingVehicleType type) {
    switch (type) {
      case ParkingVehicleType.bike:
        return Icons.two_wheeler_rounded;
      case ParkingVehicleType.ev:
        return Icons.electric_car_rounded;
      case ParkingVehicleType.handicap:
        return Icons.accessible_forward_rounded;
      case ParkingVehicleType.vip:
        return Icons.star_rounded;
      case ParkingVehicleType.car:
        return Icons.directions_car_rounded;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full Screen — separate Scaffold with zoom controls
// ─────────────────────────────────────────────────────────────────────────────
class _FullScreenSpatialScreen extends StatelessWidget {
  final ParkingFloorEntity floor;
  final int floorIndex;
  final Function(ParkingSlotEntity)? onSlotTapped;

  const _FullScreenSpatialScreen({
    required this.floor,
    required this.floorIndex,
    this.onSlotTapped,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Digital Twin (${floor.name})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AetherSpatialCanvas(
                floor: floor,
                floorIndex: floorIndex,
                onSlotTapped: onSlotTapped,
                isFullScreen: true,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _pill('Available', AppColors.accentGreen, isDark),
                  _pill('Reserved', AppColors.accentYellow, isDark),
                  _pill('Occupied', Colors.grey, isDark),
                  _pill('EV', const Color(0xFF06B6D4), isDark),
                  _pill('Bike', const Color(0xFFF97316), isDark),
                  _pill('VIP', AppColors.primary, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String label, Color color, bool isDark) {
    return Row(
      children: [
        Container(
            width: 8, height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}

class SpatialWorldPainter extends CustomPainter {
  final List<RenderableElement> elements;
  final bool isDark;

  SpatialWorldPainter({required this.elements, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.03)
          : Colors.black.withValues(alpha: 0.03)
      ..strokeWidth = 26.0
      ..strokeCap = StrokeCap.round;
    for (var elem in elements) {
      if (elem is RoadElement) canvas.drawLine(elem.start, elem.end, roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SpatialWorldPainter old) => true;
}
