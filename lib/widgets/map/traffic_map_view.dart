import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/app_provider.dart';
import '../../models/alert_model.dart';
import '../alerts/alert_detail_panel.dart';

class TrafficMapView extends StatefulWidget {
  const TrafficMapView({super.key});

  @override
  State<TrafficMapView> createState() => _TrafficMapViewState();
}

class _TrafficMapViewState extends State<TrafficMapView> {
  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  bool _firstLocationFix = false;

  @override
  void didUpdateWidget(TrafficMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final provider = context.read<AppProvider>();
    if (!_firstLocationFix && (provider.userLat != 0.0 || provider.userLng != 9.9716)) {
      _firstLocationFix = true;
      _mapController.move(LatLng(provider.userLat, provider.userLng), 15);
    }
  }

  void _updateMarkers() {
    final provider = context.read<AppProvider>();
    final alerts = provider.activeAlerts;
    
    setState(() {
      _markers.clear();
      for (var alert in alerts) {
        Color markerColor = Colors.red;
        if (alert.type == 'traffic_jam') markerColor = Colors.orange;
        if (alert.type == 'police') markerColor = Colors.blue;
        if (alert.type == 'roadblock') markerColor = Colors.purple;
        if (alert.type == 'construction') markerColor = Colors.yellow;

        _markers.add(
          Marker(
            point: LatLng(alert.latitude, alert.longitude),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showAlertDetails(alert),
              child: Icon(Icons.location_on, color: markerColor, size: 40),
            ),
          ),
        );
      }

      // Add User Location Marker (Pulse effect)
      _markers.add(
        Marker(
          point: LatLng(provider.userLat, provider.userLng),
          width: 40,
          height: 40,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
        ),
      );
    });
  }

  void _showAlertDetails(AlertModel alert) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AlertDetailPanel(alert: alert),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;

    // Reactively update style and markers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_markers.length - 1 != provider.activeAlerts.length) {
        _updateMarkers();
      }
    });

    final defaultCenter = LatLng(provider.userLat, provider.userLng);

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: isDark ? const Color(0xFF0D1117) : const Color(0xFFE8ECF0),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: defaultCenter,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.trafficsense',
                tileBuilder: isDark ? _darkModeTileBuilder : null,
              ),
              MarkerLayer(markers: _markers),
            ],
          ),
          
          // Map legend / controls over top
          Positioned(
            bottom: 160,
            right: 16,
            child: _buildMapControls(isDark),
          ),
        ],
      ),
    );
  }

  Widget _darkModeTileBuilder(BuildContext context, Widget tileWidget, TileImage tile) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
         -1,  0,  0, 0, 255,
          0, -1,  0, 0, 255,
          0,  0, -1, 0, 255,
          0,  0,  0, 1,   0,
      ]),
      child: tileWidget,
    );
  }

  Widget _buildMapControls(bool isDark) {
    return Column(
      children: [
        _buildControlButton(Icons.add_rounded, isDark, () {
          final zoom = _mapController.camera.zoom;
          _mapController.move(_mapController.camera.center, zoom + 1);
        }),
        const SizedBox(height: 8),
        _buildControlButton(Icons.remove_rounded, isDark, () {
          final zoom = _mapController.camera.zoom;
          _mapController.move(_mapController.camera.center, zoom - 1);
        }),
        const SizedBox(height: 8),
        _buildControlButton(Icons.my_location_rounded, isDark, () {
          final provider = context.read<AppProvider>();
          _mapController.move(LatLng(provider.userLat, provider.userLng), 15);
        }),
        const SizedBox(height: 8),
        _buildControlButton(Icons.layers_rounded, isDark, () {}),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark.withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
      ),
    );
  }
}
