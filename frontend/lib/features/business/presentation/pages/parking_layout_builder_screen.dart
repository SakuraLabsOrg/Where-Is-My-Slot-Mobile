import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../parking/presentation/bloc/parking_bloc.dart';
import '../../../parking/presentation/bloc/parking_event.dart';
import '../../../parking/presentation/bloc/parking_state.dart';
import '../../../parking/domain/entities/parking_entity.dart';
import '../../../parking/presentation/widgets/aether_spatial_canvas.dart';

class ParkingLayoutBuilderScreen extends StatefulWidget {
  final String areaId;
  const ParkingLayoutBuilderScreen({super.key, required this.areaId});

  @override
  State<ParkingLayoutBuilderScreen> createState() => _ParkingLayoutBuilderScreenState();
}

class _ParkingLayoutBuilderScreenState extends State<ParkingLayoutBuilderScreen> {
  late ParkingBloc _parkingBloc;
  ParkingAreaEntity? _area;
  int _step = 0; // 0=info, 1=gates, 2=zones, 3=preview

  // Step 1 — basic info
  final _nameCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  bool _isIndoor = true;
  bool _isCovered = true;

  // Step 2 — gate config (per floor)
  int _editingFloorIdx = 0;

  // Step 3 — zones editor
  // Stored as mutable copy of floors
  List<ParkingFloorEntity> _floors = [];

  @override
  void initState() {
    super.initState();
    _parkingBloc = getIt<ParkingBloc>()..add(ParkingDetailsLoadRequested(widget.areaId));
  }

  void _loadFromArea(ParkingAreaEntity area) {
    _area = area;
    _floors = List.from(area.floors);
    _nameCtrl.text = area.name;
    _feeCtrl.text = area.entryFee.toStringAsFixed(0);
    _hoursCtrl.text = area.workingHours;
    _isIndoor = area.isIndoor;
    _isCovered = area.isCovered;
  }

  void _save() {
    if (_area == null) return;
    _parkingBloc.add(ParkingLayoutSaveRequested(areaId: _area!.id, floors: _floors));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _feeCtrl.dispose();
    _hoursCtrl.dispose();
    _parkingBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: _parkingBloc,
      child: BlocConsumer<ParkingBloc, ParkingState>(
        listener: (ctx, state) {
          if (state is ParkingDetailsLoadSuccess) {
            setState(() => _loadFromArea(state.area));
          }
          if (state is ParkingActionSuccess) {
            AppSnackBar.show(
              context,
              message: state.message,
              type: SnackBarType.success,
            );
            ctx.pop();
          }
        },
        builder: (ctx, state) {
          if (_area == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              title: const Text('Layout Builder', style: TextStyle(fontWeight: FontWeight.bold)),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => context.pop(),
              ),
              actions: [
                if (_step == 3)
                  TextButton(
                    onPressed: _save,
                    child: const Text('Save', style: TextStyle(color: AppColors.accentGreen, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            body: Column(
              children: [
                _buildStepper(isDark),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: [
                        _buildStep1BasicInfo(isDark),
                        _buildStep2GateConfig(isDark),
                        _buildStep3ZonesEditor(isDark),
                        _buildStep4Preview(isDark),
                      ][_step],
                    ),
                  ),
                ),
                _buildNavBar(isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step Indicator
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStepper(bool isDark) {
    const labels = ['Basic Info', 'Gates', 'Zones', 'Preview'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == _step;
          final done = i < _step;
          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (i > 0) Expanded(child: Container(height: 2, color: done ? AppColors.accentGreen : (isDark ? AppColors.darkBorder : AppColors.border))),
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : done
                                ? AppColors.accentGreen
                                : (isDark ? AppColors.darkCardBackground : AppColors.cardBackground),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? AppColors.primary : done ? AppColors.accentGreen : (isDark ? AppColors.darkBorder : AppColors.border),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: done
                            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                            : Text('${i + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: active ? Colors.white : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText))),
                      ),
                    ),
                    if (i < labels.length - 1) Expanded(child: Container(height: 2, color: done ? AppColors.accentGreen : (isDark ? AppColors.darkBorder : AppColors.border))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                    color: active ? AppColors.primary : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border, width: 0.8)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                ),
                child: const Text('Back'),
              ),
            ),
          if (_step > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _step < 3 ? () => setState(() => _step++) : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(_step < 3 ? 'Next →' : 'Save Layout', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step 1 — Basic Info
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStep1BasicInfo(bool isDark) {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Parking Area Info', Icons.local_parking_rounded),
        const SizedBox(height: 16),
        _buildTextField(_nameCtrl, 'Parking Area Name', Icons.edit_rounded, isDark),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildTextField(_feeCtrl, 'Entry Fee (₹)', Icons.payments_rounded, isDark, keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _buildTextField(_hoursCtrl, 'Working Hours', Icons.schedule_rounded, isDark)),
          ],
        ),
        const SizedBox(height: 20),
        _sectionTitle('Facility Type', Icons.business_rounded),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildToggleTile('Indoor', Icons.home_rounded, _isIndoor, isDark, (v) => setState(() => _isIndoor = v))),
            const SizedBox(width: 12),
            Expanded(child: _buildToggleTile('Covered', Icons.roofing_rounded, _isCovered, isDark, (v) => setState(() => _isCovered = v))),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step 2 — Gate Configuration
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStep2GateConfig(bool isDark) {
    if (_floors.isEmpty) return const SizedBox.shrink();
    final floor = _floors[_editingFloorIdx];

    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Gate Configuration', Icons.sensor_door_rounded),
        const SizedBox(height: 8),
        Text(
          'Configure which direction vehicles enter and exit on each floor.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
        ),
        const SizedBox(height: 16),

        // Floor tabs
        if (_floors.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _floors.asMap().entries.map((e) {
                final sel = e.key == _editingFloorIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value.name),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _editingFloorIdx = e.key),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Entry gate
        _buildGateConfigurator(
          label: 'Entry Gate',
          icon: Icons.login_rounded,
          color: AppColors.accentGreen,
          currentDir: floor.entryGateDirection,
          currentLabel: floor.entryGateLabel ?? '',
          onDirChanged: (dir) {
            setState(() {
              _floors[_editingFloorIdx] = floor.copyWith(entryGateDirection: dir);
            });
          },
          onLabelChanged: (label) {
            setState(() {
              _floors[_editingFloorIdx] = floor.copyWith(entryGateLabel: label);
            });
          },
          isDark: isDark,
        ),
        const SizedBox(height: 20),

        // Exit gate
        _buildGateConfigurator(
          label: 'Exit Gate',
          icon: Icons.logout_rounded,
          color: AppColors.errorRed,
          currentDir: floor.exitGateDirection,
          currentLabel: floor.exitGateLabel ?? '',
          onDirChanged: (dir) {
            setState(() {
              _floors[_editingFloorIdx] = floor.copyWith(exitGateDirection: dir);
            });
          },
          onLabelChanged: (label) {
            setState(() {
              _floors[_editingFloorIdx] = floor.copyWith(exitGateLabel: label);
            });
          },
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildGateConfigurator({
    required String label,
    required IconData icon,
    required Color color,
    required GateDirection? currentDir,
    required String currentLabel,
    required ValueChanged<GateDirection> onDirChanged,
    required ValueChanged<String> onLabelChanged,
    required bool isDark,
  }) {
    final labelCtrl = TextEditingController(text: currentLabel);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 14),

          // Compass rose direction picker
          _buildCompassPicker(currentDir, onDirChanged, color, isDark),
          const SizedBox(height: 14),

          // Gate label
          TextField(
            controller: labelCtrl,
            onChanged: onLabelChanged,
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText),
            decoration: InputDecoration(
              labelText: 'Gate Label (e.g. "Main Gate")',
              prefixIcon: Icon(Icons.label_rounded, size: 18, color: color),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompassPicker(GateDirection? current, ValueChanged<GateDirection> onChanged, Color color, bool isDark) {
    Widget dirBtn(GateDirection dir, IconData icon, String hint) {
      final sel = current == dir;
      return Tooltip(
        message: hint,
        child: GestureDetector(
          onTap: () => onChanged(dir),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: sel ? color : (isDark ? AppColors.darkBorder : const Color(0xFFEEF2F6)),
              shape: BoxShape.circle,
              border: Border.all(color: sel ? color : Colors.transparent, width: 2),
              boxShadow: sel ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8)] : [],
            ),
            child: Icon(icon, size: 18, color: sel ? Colors.white : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText)),
          ),
        ),
      );
    }

    return Column(
      children: [
        Center(child: dirBtn(GateDirection.north, Icons.arrow_upward_rounded, 'North')),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            dirBtn(GateDirection.west, Icons.arrow_back_rounded, 'West'),
            const SizedBox(width: 16),
            // Center compass rose
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : const Color(0xFFE8ECF0),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.explore_rounded, size: 22, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
            ),
            const SizedBox(width: 16),
            dirBtn(GateDirection.east, Icons.arrow_forward_rounded, 'East'),
          ],
        ),
        const SizedBox(height: 6),
        Center(child: dirBtn(GateDirection.south, Icons.arrow_downward_rounded, 'South')),
        const SizedBox(height: 8),
        if (current != null)
          Text(
            'Entry facing: ${_gateDirectionName(current)}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step 3 — Zone/Lane Editor
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStep3ZonesEditor(bool isDark) {
    if (_floors.isEmpty) return const SizedBox.shrink();
    final floor = _floors[_editingFloorIdx];

    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Zone & Lane Builder', Icons.grid_view_rounded),
        const SizedBox(height: 8),
        Text(
          'Each zone has a drive lane with parking bays on both sides. Add up to 6 zones per floor.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
        ),
        const SizedBox(height: 16),

        if (_floors.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _floors.asMap().entries.map((e) {
                final sel = e.key == _editingFloorIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(label: Text(e.value.name), selected: sel, selectedColor: AppColors.primary, onSelected: (_) => setState(() => _editingFloorIdx = e.key)),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 16),

        // Existing zones
        ...floor.sections.asMap().entries.map((e) => _buildZoneCard(e.value, e.key, floor, isDark)),

        const SizedBox(height: 12),

        // Add zone button
        if (floor.sections.length < 6)
          GestureDetector(
            onTap: () => _addZone(floor),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  width: 1.5,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text('Add Zone / Lane', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildZoneCard(ParkingSectionEntity section, int idx, ParkingFloorEntity floor, bool isDark) {
    final sectionColors = [AppColors.accentGreen, AppColors.primary, AppColors.accentYellow, const Color(0xFF06B6D4), const Color(0xFFF97316), const Color(0xFFEC4899)];
    final color = sectionColors[idx % sectionColors.length];
    final nameCtrl = TextEditingController(text: section.name);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: nameCtrl,
                  onChanged: (v) => _updateSection(idx, section.copyWith(name: v)),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText),
                  decoration: const InputDecoration(isDense: true, border: InputBorder.none, hintText: 'Zone Name'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () => _removeZone(idx),
                color: AppColors.errorRed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              // Zone type
              Expanded(
                child: _buildDropdownField<String>(
                  label: 'Type',
                  value: section.zoneType ?? 'general',
                  items: const ['general', 'ev', 'vip', 'bike', 'handicap'],
                  itemLabel: (v) => v.toUpperCase(),
                  onChanged: (v) => _updateSection(idx, section.copyWith(zoneType: v)),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 10),
              // Slots per side
              Expanded(
                child: _buildDropdownField<int>(
                  label: 'Slots / Side',
                  value: section.slotsPerSide,
                  items: const [4, 5, 6, 7, 8, 9, 10, 12],
                  itemLabel: (v) => '$v',
                  onChanged: (v) {
                    final newSlots = _generateSlots(section.id, section.name[0], v ?? 10, section.zoneType);
                    _updateSection(idx, section.copyWith(slotsPerSide: v, slots: newSlots));
                  },
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Two-way toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Two-Way Traffic', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText)),
              Switch(
                value: section.isTwoWay,
                onChanged: (v) => _updateSection(idx, section.copyWith(isTwoWay: v)),
                activeColor: AppColors.primary,
              ),
            ],
          ),
          // Live stats
          Row(
            children: [
              Icon(Icons.local_parking_rounded, size: 13, color: color),
              const SizedBox(width: 4),
              Text('${section.slotsPerSide * 2} total slots  •  Lane: ${section.isTwoWay ? "Two-Way" : "One-Way"}',
                  style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText)),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step 4 — Preview
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStep4Preview(bool isDark) {
    final floor = _floors.isNotEmpty ? _floors[_editingFloorIdx] : null;

    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Live Preview', Icons.preview_rounded),
        const SizedBox(height: 8),
        Text(
          'This is exactly how customers will see your parking floor plan.',
          style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText),
        ),
        const SizedBox(height: 16),

        if (_floors.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _floors.asMap().entries.map((e) {
                final sel = e.key == _editingFloorIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 12),
                  child: ChoiceChip(label: Text(e.value.name), selected: sel, selectedColor: AppColors.primary, onSelected: (_) => setState(() => _editingFloorIdx = e.key)),
                );
              }).toList(),
            ),
          ),

        if (floor != null)
          AetherSpatialCanvas(
            floor: floor,
            floorIndex: _editingFloorIdx,
          ),

        const SizedBox(height: 20),

        // Summary card
        if (floor != null)
          _buildSummaryCard(floor, isDark),
      ],
    );
  }

  Widget _buildSummaryCard(ParkingFloorEntity floor, bool isDark) {
    final totalSlots = floor.sections.fold(0, (sum, s) => sum + s.slots.length);
    final evZones = floor.sections.where((s) => s.zoneType == 'ev').length;
    final vipZones = floor.sections.where((s) => s.zoneType == 'vip').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Floor Summary', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 12),
          _summaryRow('Total Slots', '$totalSlots', Icons.local_parking_rounded, isDark),
          _summaryRow('Zones', '${floor.sections.length}', Icons.grid_view_rounded, isDark),
          if (evZones > 0) _summaryRow('EV Zones', '$evZones', Icons.electric_car_rounded, isDark),
          if (vipZones > 0) _summaryRow('VIP Zones', '$vipZones', Icons.star_rounded, isDark),
          if (floor.entryGateLabel != null)
            _summaryRow('Entry Gate', '${floor.entryGateLabel} • ${_gateDirectionName(floor.entryGateDirection!)}', Icons.login_rounded, isDark),
          if (floor.exitGateLabel != null)
            _summaryRow('Exit Gate', '${floor.exitGateLabel} • ${_gateDirectionName(floor.exitGateDirection!)}', Icons.logout_rounded, isDark),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────────
  void _addZone(ParkingFloorEntity floor) {
    final idx = floor.sections.length;
    final prefix = String.fromCharCode(65 + idx); // A, B, C ...
    final slotsPerSide = 6;
    final newSection = ParkingSectionEntity(
      id: '${floor.id}-zone-$idx-${DateTime.now().millisecondsSinceEpoch}',
      name: 'Lane $prefix',
      zoneType: 'general',
      laneCount: 1,
      slotsPerSide: slotsPerSide,
      isTwoWay: true,
      slots: _generateSlots('z$idx', prefix, slotsPerSide, 'general'),
    );
    setState(() {
      _floors[_editingFloorIdx] = floor.copyWith(sections: [...floor.sections, newSection]);
    });
  }

  void _removeZone(int sectionIdx) {
    final floor = _floors[_editingFloorIdx];
    final sections = List<ParkingSectionEntity>.from(floor.sections)..removeAt(sectionIdx);
    setState(() {
      _floors[_editingFloorIdx] = floor.copyWith(sections: sections);
    });
  }

  void _updateSection(int sectionIdx, ParkingSectionEntity updated) {
    final floor = _floors[_editingFloorIdx];
    final sections = List<ParkingSectionEntity>.from(floor.sections)..[sectionIdx] = updated;
    setState(() {
      _floors[_editingFloorIdx] = floor.copyWith(sections: sections);
    });
  }

  List<ParkingSlotEntity> _generateSlots(String sectionId, String prefix, int slotsPerSide, String? zoneType) {
    final type = switch (zoneType) {
      'ev' => ParkingVehicleType.ev,
      'vip' => ParkingVehicleType.vip,
      'bike' => ParkingVehicleType.bike,
      'handicap' => ParkingVehicleType.handicap,
      _ => ParkingVehicleType.car,
    };
    return List.generate(slotsPerSide * 2, (i) {
      final isTop = i < slotsPerSide;
      final col = i % slotsPerSide;
      final label = isTop ? '$prefix${col + 1}' : '$prefix${col + slotsPerSide + 1}';
      return ParkingSlotEntity(
        id: '$sectionId-slot-$i',
        slotNumber: label,
        vehicleType: type,
        state: ParkingSlotState.available,
        rowIndex: isTop ? 0 : 1,
        colIndex: col,
      );
    });
  }

  String _gateDirectionName(GateDirection d) {
    switch (d) {
      case GateDirection.north: return 'North ↑';
      case GateDirection.south: return 'South ↓';
      case GateDirection.east: return 'East →';
      case GateDirection.west: return 'West ←';
    }
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    bool isDark, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildToggleTile(String label, IconData icon, bool value, bool isDark, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: value ? AppColors.primary.withValues(alpha: 0.1) : (isDark ? AppColors.darkCardBackground : AppColors.cardBackground),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: value ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: value ? AppColors.primary : (isDark ? AppColors.darkSecondaryText : AppColors.secondaryText)),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 13, color: value ? AppColors.primary : (isDark ? AppColors.darkPrimaryText : AppColors.primaryText), fontWeight: value ? FontWeight.bold : FontWeight.normal)),
            const Spacer(),
            Icon(value ? Icons.check_circle_rounded : Icons.circle_outlined, size: 18, color: value ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border)),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
    required bool isDark,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      items: items
          .map((item) => DropdownMenuItem<T>(value: item, child: Text(itemLabel(item), style: const TextStyle(fontSize: 13))))
          .toList(),
    );
  }
}
