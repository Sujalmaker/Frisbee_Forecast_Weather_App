import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../settings/services/settings_service.dart';
import '../models/map_state.dart';
import '../view_models/map_view_model.dart';

class MapView extends StatefulWidget {
  const MapView({required this.settingsService, super.key});

  final SettingsService settingsService;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final _viewModel = MapViewModel();
  final _mapController = MapController();

  @override
  void dispose() {
    _viewModel.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _zoom(double delta) {
    _mapController.move(
      _mapController.camera.center,
      (_mapController.camera.zoom + delta).clamp(10.0, 18.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final topPad = MediaQuery.of(context).padding.top;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        final selected = state.selectedField;

        return Stack(
          children: [
            // ── Map ─────────────────────────────────────────────────────────
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(52.207, 0.116),
                initialZoom: 14.2,
                minZoom: 10.0,
                maxZoom: 18.0,
                onTap: (tapPos, latLng) => _viewModel.selectField(null),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.frisbee_forecast',
                  tileBuilder: _darkTileBuilder,
                ),
                // Field area overlays
                CircleLayer(
                  circles: state.fields.map((field) {
                    final isSelected = field.id == state.selectedFieldId;
                    return CircleMarker(
                      point: LatLng(field.lat, field.lng),
                      radius: field.radiusMeters,
                      useRadiusInMeter: true,
                      color: isSelected
                          ? const Color(0xFFFF8A3D).withValues(alpha: 0.22)
                          : _scoreColor(field.frisbeeScore)
                              .withValues(alpha: 0.10),
                      borderColor: isSelected
                          ? const Color(0xFFFF8A3D).withValues(alpha: 0.85)
                          : _scoreColor(field.frisbeeScore)
                              .withValues(alpha: 0.45),
                      borderStrokeWidth: isSelected ? 2.5 : 1.5,
                    );
                  }).toList(),
                ),
                // Score badge markers
                MarkerLayer(
                  markers: state.fields.map((field) {
                    final isSelected = field.id == state.selectedFieldId;
                    return Marker(
                      point: LatLng(field.lat, field.lng),
                      width: isSelected ? 56 : 50,
                      height: isSelected ? 56 : 50,
                      child: GestureDetector(
                        onTap: () {
                          if (state.selectedFieldId == field.id) {
                            _viewModel.selectField(null);
                          } else {
                            _viewModel.selectField(field.id);
                            _mapController.move(
                              LatLng(field.lat, field.lng),
                              _mapController.camera.zoom,
                            );
                          }
                        },
                        child: _ScoreBadge(
                          score: field.frisbeeScore,
                          selected: isSelected,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // ── Top-left info panel ──────────────────────────────────────────
            Positioned(
              top: topPad + 12,
              left: 12,
              right: 80,
              child: _InfoPanel(
                selected: selected,
                totalCount: state.fields.length,
              ),
            ),

            // ── Top-right action buttons ─────────────────────────────────────
            Positioned(
              top: topPad + 12,
              right: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MapIconButton(
                    icon: Icons.list_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  _MapIconButton(
                    icon: Icons.layers_rounded,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // ── Zoom controls bottom-right (above nav bar) ───────────────────
            Positioned(
              right: 12,
              bottom: bottomPad + 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MapIconButton(
                    icon: Icons.add_rounded,
                    onTap: () => _zoom(1),
                  ),
                  const SizedBox(height: 8),
                  _MapIconButton(
                    icon: Icons.remove_rounded,
                    onTap: () => _zoom(-1),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Dark tile filter ─────────────────────────────────────────────────────────

Widget _darkTileBuilder(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) {
  return ColorFiltered(
    colorFilter: const ColorFilter.matrix(<double>[
      0.30, 0.59, 0.11, 0, 0,
      0.30, 0.59, 0.11, 0, 0,
      0.30, 0.59, 0.11, 0, 0,
      0,    0,    0,    1, 0,
    ]),
    child: ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        -1,  0,  0, 0, 255,
         0, -1,  0, 0, 255,
         0,  0, -1, 0, 255,
         0,  0,  0, 1, 0,
      ]),
      child: tileWidget,
    ),
  );
}

Color _scoreColor(double score) {
  if (score >= 8.0) return const Color(0xFF66BB6A);
  if (score >= 6.5) return const Color(0xFFFF8A3D);
  return const Color(0xFFEF5350);
}

// ── Score badge ──────────────────────────────────────────────────────────────

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score, required this.selected});

  final double score;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFFF8A3D) : const Color(0xFF1C2028);
    final border = selected
        ? const Color(0xFFFFAD6A)
        : Colors.white.withValues(alpha: 0.18);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: selected ? 2.5 : 1.5),
        boxShadow: [
          BoxShadow(
            color: selected
                ? const Color(0xFFFF8A3D).withValues(alpha: 0.45)
                : Colors.black.withValues(alpha: 0.35),
            blurRadius: selected ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        score.toStringAsFixed(1),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}

// ── Info panel ───────────────────────────────────────────────────────────────

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.selected, required this.totalCount});

  final PlayingField? selected;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: selected == null
          ? _DefaultPanel(totalCount: totalCount, key: const ValueKey('default'))
          : _FieldPanel(field: selected!, key: ValueKey(selected!.id)),
    );
  }
}

class _DefaultPanel extends StatelessWidget {
  const _DefaultPanel({required this.totalCount, super.key});

  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return _PanelContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Cambridge',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '$totalCount parks and grounds highlighted',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Showing frisbee score',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldPanel extends StatelessWidget {
  const _FieldPanel({required this.field, super.key});

  final PlayingField field;

  @override
  Widget build(BuildContext context) {
    return _PanelContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  field.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _scoreColor(field.frisbeeScore),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  field.frisbeeScore.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            field.categoryLabel,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelContainer extends StatelessWidget {
  const _PanelContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF191C22).withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── Map icon button ──────────────────────────────────────────────────────────

class _MapIconButton extends StatelessWidget {
  const _MapIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF191C22).withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 22),
        ),
      ),
    );
  }
}
