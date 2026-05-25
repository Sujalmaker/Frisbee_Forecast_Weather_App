import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/weather_service.dart';
import '../../calendar/view_models/calendar_view_model.dart';
import '../../calendar/views/new_event_view.dart';
import '../../settings/models/settings_state.dart';
import '../../settings/services/settings_service.dart';
import '../models/map_state.dart';
import '../view_models/map_view_model.dart';

class MapView extends StatefulWidget {
  const MapView({
    required this.settingsService,
    required this.weatherService,
    required this.calendarViewModel,
    required this.onEventCreated,
    super.key,
  });

  final SettingsService settingsService;
  final WeatherService weatherService;
  final CalendarViewModel calendarViewModel;
  final VoidCallback onEventCreated;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {  
  late final MapViewModel _viewModel;
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _viewModel = MapViewModel(
      weatherService: widget.weatherService,
      settingsService: widget.settingsService,
    );
    _viewModel.loadWeather();
  }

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

  void _openFieldMenu(BuildContext ctx) {
    final fields = _viewModel.state.fields;
    showModalBottomSheet<PlayingField>(
      context: ctx,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF191C22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FieldSheet(fields: fields),
    ).then((field) {
      if (field != null) {
        _viewModel.selectField(field.id);
        _mapController.move(LatLng(field.lat, field.lng), 15.5);
      }
    });
  }

  Future<void> _scheduleGame(BuildContext ctx, PlayingField field) async {
    final event = await Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => NewEventView(
          settingsService: widget.settingsService,
          initialLocation: field.name,
        ),
      ),
    );
    if (event != null) {
      widget.calendarViewModel.addEvent(event);
      widget.onEventCreated();
    }
  }

  void _openMetricMenu(BuildContext ctx) {
    final current = _viewModel.state.metric;
    showModalBottomSheet<MapMetric>(
      context: ctx,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF191C22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _MetricSheet(current: current),
    ).then((metric) {
      if (metric != null) _viewModel.setMetric(metric);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        final selected = state.selectedField;
        final settings = widget.settingsService.state;

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: const LatLng(52.207, 0.116),
                initialZoom: 14.8,
                minZoom: 11.5,
                maxZoom: 19.0,
                cameraConstraint: CameraConstraint.containCenter(
                  bounds: LatLngBounds(
                    const LatLng(52.165, 0.075),
                    const LatLng(52.245, 0.165),
                  ),
                ),
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onTap: (tapPos, latLng) => _viewModel.selectField(null),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.frisbee_forecast',
                ),
                CircleLayer(
                  circles: state.fields.map((field) {
                    final isSelected = field.id == state.selectedFieldId;
                    final color = _scoreColor(field.frisbeeScore);
                    return CircleMarker(
                      point: LatLng(field.lat, field.lng),
                      radius: field.radiusMeters,
                      useRadiusInMeter: true,
                      color: color.withValues(alpha: isSelected ? 0.18 : 0.07),
                      borderColor: color.withValues(
                        alpha: isSelected ? 0.80 : 0.38,
                      ),
                      borderStrokeWidth: isSelected ? 2.0 : 1.2,
                    );
                  }).toList(),
                ),
                MarkerLayer(
                  markers: state.fields.map((field) {
                    final isSelected = field.id == state.selectedFieldId;
                    final pos = LatLng(field.lat, field.lng);
                    return Marker(
                      point: pos,
                      width: isSelected ? 58 : 52,
                      height: isSelected ? 58 : 52,
                      child: GestureDetector(
                        onTap: () {
                          if (state.selectedFieldId == field.id) {
                            _viewModel.selectField(null);
                          } else {
                            _viewModel.selectField(field.id);
                            _mapController.move(
                              pos,
                              _mapController.camera.zoom,
                            );
                          }
                        },
                        child: _Badge(
                          label: field.metricText(state.metric, settings),
                          selected: isSelected,
                          scoreColor: _scoreColor(field.frisbeeScore),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // ── Overlays ─────────────────────────────────────────────────────
            SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Top-left info panel — stretches to just left of the buttons
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 66,
                    child: _InfoPanel(
                      selected: selected,
                      totalCount: state.fields.length,
                      metric: state.metric,
                      settings: settings
                    ),
                  ),

                  // Top-right buttons
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MapIconButton(
                          icon: Icons.list_rounded,
                          onTap: () => _openFieldMenu(context),
                        ),
                        const SizedBox(height: 8),
                        _MapIconButton(
                          icon: Icons.layers_rounded,
                          onTap: () => _openMetricMenu(context),
                        ),
                      ],
                    ),
                  ),

                  // Zoom controls
                  Positioned(
                    right: 12,
                    bottom: 16,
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

                  // Schedule button — appears when a field is selected
                  if (selected != null)
                    Positioned(
                      left: 12,
                      bottom: 16,
                      child: _ScheduleButton(
                        onTap: () => _scheduleGame(context, selected),
                      ),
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

// ── Score colour ─────────────────────────────────────────────────────────────

Color _scoreColor(double? score) {
  if (score == null) return const Color(0xFF6B7280); // gray — loading
  if (score >= 8.0) return const Color(0xFF66BB6A);  // green
  if (score >= 7.0) return const Color(0xFFFF8A3D);  // orange
  return const Color(0xFFEF5350);                     // red
}

// ── Badge ─────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.selected,
    required this.scoreColor,
  });

  final String label;
  final bool selected;
  final Color scoreColor;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected
                ? scoreColor.withValues(alpha: 0.55)
                : const Color(0xFF1C2028).withValues(alpha: 0.50),
            border: Border.all(
              color: scoreColor.withValues(alpha: selected ? 0.95 : 0.65),
              width: selected ? 2.5 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? scoreColor.withValues(alpha: 0.5)
                    : Colors.black.withValues(alpha: 0.45),
                blurRadius: selected ? 14 : 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _FrisbeePainter(
              ringColor: selected
                  ? Colors.white.withValues(alpha: 0.18)
                  : scoreColor.withValues(alpha: 0.25),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FrisbeePainter extends CustomPainter {
  const _FrisbeePainter({required this.ringColor});

  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Concentric rings simulating frisbee ridges
    for (final fraction in [0.72, 0.50, 0.30]) {
      canvas.drawCircle(Offset(cx, cy), (size.width / 2) * fraction, paint);
    }

    // Subtle centre dome highlight
    final domePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy - 3), radius: size.width * 0.22));
    canvas.drawCircle(Offset(cx, cy - 3), size.width * 0.22, domePaint);
  }

  @override
  bool shouldRepaint(_FrisbeePainter old) => old.ringColor != ringColor;
}

// ── Info panel ───────────────────────────────────────────────────────────────

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.selected,
    required this.totalCount,
    required this.metric,
    required this.settings
  });

  final PlayingField? selected;
  final int totalCount;
  final MapMetric metric;
  final SettingsState settings;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: selected == null
          ? _DefaultPanel(
              totalCount: totalCount,
              metric: metric,
              key: const ValueKey('default'),
            )
          : _FieldPanel(
              field: selected!,
              metric: metric,
              settings: settings,
              key: ValueKey(selected!.id),
            ),
    );
  }
}

class _DefaultPanel extends StatelessWidget {
  const _DefaultPanel({
    required this.totalCount,
    required this.metric,
    super.key,
  });

  final int totalCount;
  final MapMetric metric;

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
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.layers_rounded,
                size: 12,
                color: Colors.white.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 5),
              Text(
                metric.label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldPanel extends StatelessWidget {
  const _FieldPanel({required this.field, required this.metric, required this.settings, super.key});

  final PlayingField field;
  final MapMetric metric;
  final SettingsState settings;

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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    field.institution ??
                        (field.category == 'public'
                            ? 'Public park'
                            : 'University'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _scoreColor(field.frisbeeScore),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  field.metricText(metric, settings),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            field.name,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          decoration: BoxDecoration(
            color: const Color(0xFF191C22).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: const Color(0xFF191C22).withValues(alpha: 0.88),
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
              child: Icon(
                icon,
                color: Colors.white.withValues(alpha: 0.82),
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Schedule button ──────────────────────────────────────────────────────────

class _ScheduleButton extends StatelessWidget {
  const _ScheduleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: const Color(0xFFFF8A3D).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Schedule a Game',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Field list bottom sheet ──────────────────────────────────────────────────

class _FieldSheet extends StatefulWidget {
  const _FieldSheet({required this.fields});

  final List<PlayingField> fields;

  @override
  State<_FieldSheet> createState() => _FieldSheetState();
}

class _FieldSheetState extends State<_FieldSheet> {
  String _query = '';

  static const _categoryOrder = ['public', 'university', 'college'];

  List<PlayingField> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.fields
        .where((f) => q.isEmpty || f.name.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) {
        final ci = _categoryOrder
            .indexOf(a.category)
            .compareTo(_categoryOrder.indexOf(b.category));
        return ci != 0 ? ci : a.name.compareTo(b.name);
      });
  }

  String _categoryHeader(String category) {
    switch (category) {
      case 'public':
        return 'PUBLIC PARKS & OPEN SPACES';
      case 'university':
        return 'UNIVERSITY GROUNDS';
      case 'college':
        return 'COLLEGE GROUNDS';
      default:
        return category.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = _filtered;
    final grouped = <String, List<PlayingField>>{};
    for (final f in fields) {
      grouped.putIfAbsent(f.category, () => []).add(f);
    }
    final sections = <Object>[];
    for (final cat in _categoryOrder) {
      final items = grouped[cat];
      if (items != null && items.isNotEmpty) {
        sections.add(cat);
        sections.addAll(items);
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Colors.white54,
                  size: 20,
                ),
                hintText: 'Search fields…',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF20242B),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: sections.length,
              itemBuilder: (context, i) {
                final item = sections[i];
                if (item is String) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      _categoryHeader(item),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  );
                }
                final field = item as PlayingField;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  title: Text(
                    field.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: field.institution != null
                      ? Text(
                          field.institution!,
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        )
                      : null,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _scoreColor(field.frisbeeScore),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      field.frisbeeScore?.toStringAsFixed(1) ?? '--',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () => Navigator.pop(context, field),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Metric selector bottom sheet ─────────────────────────────────────────────

class _MetricSheet extends StatelessWidget {
  const _MetricSheet({required this.current});

  final MapMetric current;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Show on map',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final metric in MapMetric.values)
            _MetricTile(
              metric: metric,
              selected: metric == current,
              onTap: () => Navigator.pop(context, metric),
            ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.metric,
    required this.selected,
    required this.onTap,
  });

  final MapMetric metric;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon {
    switch (metric) {
      case MapMetric.frisbeeScore:
        return Icons.sports_outlined;
      case MapMetric.precipitation:
        return Icons.water_drop_outlined;
      case MapMetric.windSpeed:
        return Icons.air_outlined;
      case MapMetric.temperature:
        return Icons.thermostat_outlined;
      case MapMetric.uvIndex:
        return Icons.wb_sunny_outlined;
      case MapMetric.pollen:
        return Icons.grass_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFFF8A3D).withValues(alpha: 0.15)
            : const Color(0xFF20242B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? const Color(0xFFFF8A3D).withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          _icon,
          color: selected ? const Color(0xFFFF8A3D) : Colors.white54,
        ),
        title: Text(
          metric.label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        subtitle: Text(
          metric.subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.45),
            fontSize: 12,
          ),
        ),
        trailing: selected
            ? const Icon(Icons.check_rounded, color: Color(0xFFFF8A3D))
            : null,
      ),
    );
  }
}
