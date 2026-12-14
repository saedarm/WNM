import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../services/places_service.dart';
import '../services/wing_repository.dart';
import '../services/auth_service.dart';
import '../models/wing_experience.dart';
import '../theme.dart';

// *** REPLACE WITH YOUR GOOGLE PLACES API KEY ***
const _placesApiKey = 'YOUR_PLACES_API_KEY_HERE';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _places = PlacesService(_placesApiKey);
  final _repo = WingRepository();
  final _auth = AuthService();
  GoogleMapController? _mapCtrl;
  final Set<Marker> _markers = {};
  bool _loading = true;
  String? _errorMsg;

  // Currently selected restaurant for the bottom sheet
  NearbyRestaurant? _selected;

  // Nearby restaurants cache
  List<NearbyRestaurant> _restaurants = [];

  // User location
  LatLng? _userLocation;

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
    _initLocation();
  }

  Future<void> _initLocation() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      // Check & request location permissions
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }

      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        // Fall back to default center (Cincinnati)
        _userLocation = _defaultCenter;
      } else {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
        _userLocation = LatLng(pos.latitude, pos.longitude);
      }
    } catch (_) {
      _userLocation = _defaultCenter;
    }

    await _searchNearby();
  }

  Future<void> _searchNearby() async {
    if (_userLocation == null) return;
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    try {
      _restaurants = await _places.nearbyWingSearch(
        _userLocation!.latitude,
        _userLocation!.longitude,
      );

      _buildMarkers();

      // Move camera to user location
      _mapCtrl?.animateCamera(
        CameraUpdate.newLatLngZoom(_userLocation!, 12),
      );
    } catch (e) {
      setState(() => _errorMsg = 'Could not load restaurants. Check connection.');
    }

    setState(() => _loading = false);
  }

  void _buildMarkers() {
    _markers.clear();

    for (final r in _restaurants) {
      _markers.add(
        Marker(
          markerId: MarkerId(r.placeId),
          position: LatLng(r.lat, r.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          onTap: () => _onMarkerTap(r),
        ),
      );
    }
  }

  void _onMarkerTap(NearbyRestaurant restaurant) {
    setState(() => _selected = restaurant);
    _showRestaurantSheet(restaurant);
  }

  void _showRestaurantSheet(NearbyRestaurant r) {
    showModalBottomSheet(
      context: context,
      backgroundColor: WingColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: WingColors.textSecondary.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Photo (if available)
              if (r.photoRef != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _places.photoUrl(r.photoRef!),
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              if (r.photoRef != null) const SizedBox(height: 12),

              // Restaurant name
              Text(
                r.name,
                style: const TextStyle(
                  color: WingColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),

              // Address
              Text(
                r.address,
                style: const TextStyle(
                  color: WingColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),

              // Rating + open status row
              Row(
                children: [
                  if (r.rating != null) ...[
                    Icon(Icons.star, color: WingColors.wingAmber, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      r.rating!.toStringAsFixed(1),
                      style: const TextStyle(
                        color: WingColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (r.totalRatings != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '(${r.totalRatings})',
                        style: const TextStyle(
                          color: WingColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(width: 16),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: r.isOpen
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      r.isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        color: r.isOpen ? Colors.green : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Rate These Wings button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx); // close sheet
                    if (!_auth.isLoggedIn) {
                      _showLoginPrompt(r);
                      return;
                    }
                    _navigateToRate(r);
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text(
                    'Rate These Wings',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: WingColors.wingOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLoginPrompt(NearbyRestaurant r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: WingColors.darkCard,
        title: const Text(
          'Account Required',
          style: TextStyle(color: WingColors.textPrimary),
        ),
        content: const Text(
          'Create a free account to log and rate your wing experiences.',
          style: TextStyle(color: WingColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/register');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: WingColors.wingOrange,
            ),
            child: const Text('Sign Up'),
          ),
        ],
      ),
    );
  }

  void _navigateToRate(NearbyRestaurant r) {
    Navigator.pushNamed(
      context,
      '/add',
      arguments: {
        'restaurant': r.name,
        'address': r.address,
        'lat': r.lat,
        'lng': r.lng,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Wings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _searchNearby,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            style: _darkStyle,
            initialCameraPosition: CameraPosition(
              target: _userLocation ?? _defaultCenter,
              zoom: 12,
            ),
            markers: _markers,
            onMapCreated: (ctrl) {
              _mapCtrl = ctrl;
              if (_userLocation != null && _restaurants.isNotEmpty) {
                ctrl.animateCamera(
                  CameraUpdate.newLatLngZoom(_userLocation!, 12),
                );
              }
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
          ),

          // Search radius info
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: WingColors.darkCard.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _loading
                      ? 'Searching for wing spots...'
                      : '${_restaurants.length} wing spot${_restaurants.length == 1 ? '' : 's'} nearby',
                  style: const TextStyle(
                    color: WingColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // Error message
          if (_errorMsg != null)
            Positioned(
              bottom: 80,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: WingColors.wingRed.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Legend
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: WingColors.darkCard.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Wing Spots',
                    style: TextStyle(
                      color: WingColors.textPrimary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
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
}
