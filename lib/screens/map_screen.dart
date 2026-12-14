import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/wing_repository.dart';
import '../services/auth_service.dart';
import '../models/wing_experience.dart';
import '../theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _repo = WingRepository();
  final _auth = AuthService();
  GoogleMapController? _mapCtrl;
  final Set<Marker> _markers = {};
  bool _loading = true;
  bool _showMine = true;
  bool _showPublic = true;

  // Dark map style
  static const _darkStyle = '''[
    {"elementType":"geometry","stylers":[{"color":"#1d2c4d"}]},
    {"elementType":"labels.text.fill","stylers":[{"color":"#8ec3b9"}]},
    {"elementType":"labels.text.stroke","stylers":[{"color":"#1a3646"}]},
    {"featureType":"water","elementType":"geometry.fill","stylers":[{"color":"#0e1626"}]},
    {"featureType":"road","elementType":"geometry","stylers":[{"color":"#304a7d"}]},
    {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#283d6a"}]}
  ]''';

  // Cincinnati default center
  static const _defaultCenter = LatLng(39.1031, -84.5120);

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  Future<void> _loadMarkers() async {
    setState(() => _loading = true);
    _markers.clear();

    try {
      // Public experiences
      if (_showPublic) {
        final publicExps = await _repo.fetchAllPublic();
        for (final exp in publicExps) {
          if (exp.latitude != null && exp.longitude != null) {
            _markers.add(_buildMarker(exp, isOwn: false));
          }
        }
      }

      // User's local experiences
      if (_showMine && _auth.isLoggedIn) {
        final myExps = await _repo.getUserExperiences(_auth.userId);
        for (final exp in myExps) {
          if (exp.latitude != null && exp.longitude != null && !exp.isPublished) {
            _markers.add(_buildMarker(exp, isOwn: true));
          }
        }
      }
    } catch (_) {
      // Offline - show what we can
    }

    setState(() => _loading = false);

    // Center on markers if any
    if (_markers.isNotEmpty && _mapCtrl != null) {
      final lats = _markers.map((m) => m.position.latitude);
      final lngs = _markers.map((m) => m.position.longitude);
      final bounds = LatLngBounds(
        southwest: LatLng(lats.reduce((a, b) => a < b ? a : b),
            lngs.reduce((a, b) => a < b ? a : b)),
        northeast: LatLng(lats.reduce((a, b) => a > b ? a : b),
            lngs.reduce((a, b) => a > b ? a : b)),
      );
      _mapCtrl!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
    }
  }

  Marker _buildMarker(WingExperience exp, {required bool isOwn}) {
    // Color by rating: orange 4-5, amber 3-4, red <3
    // User's own unpublished: blue
    final hue = isOwn
        ? BitmapDescriptor.hueBlue
        : exp.overallRating >= 4
            ? BitmapDescriptor.hueOrange
            : exp.overallRating >= 3
                ? BitmapDescriptor.hueYellow
                : BitmapDescriptor.hueRed;

    return Marker(
      markerId: MarkerId('${isOwn ? "my" : "pub"}_${exp.id}'),
      position: LatLng(exp.latitude!, exp.longitude!),
      icon: BitmapDescriptor.defaultMarkerWithHue(hue),
      infoWindow: InfoWindow(
        title: exp.restaurant,
        snippet:
            '${exp.overallRating.toStringAsFixed(1)}★ by ${exp.userName}${isOwn ? " (yours)" : ""}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wing Map'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadMarkers),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            style: _darkStyle,
            initialCameraPosition: const CameraPosition(
              target: _defaultCenter,
              zoom: 11,
            ),
            markers: _markers,
            onMapCreated: (ctrl) {
              _mapCtrl = ctrl;
              if (_markers.isNotEmpty) _loadMarkers();
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),

          // Legend
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: WingColors.darkCard.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _legendItem(Colors.orange, '4-5★'),
                  _legendItem(Colors.amber, '3-4★'),
                  _legendItem(Colors.red, '< 3★'),
                  if (_auth.isLoggedIn) _legendItem(Colors.blue, 'Yours (local)'),
                ],
              ),
            ),
          ),

          // Filter toggles
          Positioned(
            top: 12,
            right: 12,
            child: Column(
              children: [
                _toggleButton(
                  icon: Icons.public,
                  label: 'Public',
                  active: _showPublic,
                  onTap: () {
                    setState(() => _showPublic = !_showPublic);
                    _loadMarkers();
                  },
                ),
                const SizedBox(height: 8),
                if (_auth.isLoggedIn)
                  _toggleButton(
                    icon: Icons.person,
                    label: 'Mine',
                    active: _showMine,
                    onTap: () {
                      setState(() => _showMine = !_showMine);
                      _loadMarkers();
                    },
                  ),
              ],
            ),
          ),

          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: WingColors.wingOrange),
            ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12, height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: WingColors.textPrimary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _toggleButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? WingColors.wingOrange.withValues(alpha: 0.9)
              : WingColors.darkCard.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16,
                color: active ? Colors.white : WingColors.textSecondary),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                  color: active ? Colors.white : WingColors.textSecondary,
                  fontSize: 12,
                )),
          ],
        ),
      ),
    );
  }
}
