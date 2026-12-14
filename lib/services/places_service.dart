import 'dart:convert';
import 'package:http/http.dart' as http;

class PlacePrediction {
  final String placeId;
  final String description;
  PlacePrediction({required this.placeId, required this.description});
}

class PlaceDetails {
  final String name;
  final String address;
  final double lat;
  final double lng;
  PlaceDetails({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
  });
}

/// A nearby restaurant returned by the Places Nearby Search API.
class NearbyRestaurant {
  final String placeId;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final double? rating;
  final int? totalRatings;
  final bool isOpen;
  final String? photoRef; // photo_reference for fetching a thumbnail

  NearbyRestaurant({
    required this.placeId,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.rating,
    this.totalRatings,
    this.isOpen = false,
    this.photoRef,
  });
}

class PlacesService {
  final String _apiKey;
  PlacesService(this._apiKey);

  /// Autocomplete for the add/edit form.
  Future<List<PlacePrediction>> autocomplete(String query) async {
    if (query.length < 2) return [];
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json'
      '?input=${Uri.encodeComponent(query)}'
      '&types=restaurant|food|bar|cafe'
      '&key=$_apiKey',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) return [];
    final data = json.decode(res.body);
    final predictions = data['predictions'] as List<dynamic>? ?? [];
    return predictions
        .map((p) => PlacePrediction(
              placeId: p['place_id'] as String,
              description: p['description'] as String,
            ))
        .toList();
  }

  /// Get place details (name, address, coordinates).
  Future<PlaceDetails?> getDetails(String placeId) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/details/json'
      '?place_id=$placeId'
      '&fields=name,formatted_address,geometry'
      '&key=$_apiKey',
    );
    final res = await http.get(url);
    if (res.statusCode != 200) return null;
    final data = json.decode(res.body);
    final result = data['result'];
    if (result == null) return null;
    final loc = result['geometry']?['location'];
    return PlaceDetails(
      name: result['name'] ?? '',
      address: result['formatted_address'] ?? '',
      lat: (loc?['lat'] as num?)?.toDouble() ?? 0,
      lng: (loc?['lng'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Search for wing / chicken restaurants near a location.
  /// Uses the Places API (New) Text Search endpoint.
  /// [radiusMeters] defaults to 8000 (~5 miles).
  Future<List<NearbyRestaurant>> nearbyWingSearch(
    double lat,
    double lng, {
    int radiusMeters = 8000,
  }) async {
    final url = Uri.parse(
      'https://places.googleapis.com/v1/places:searchText',
    );

    final body = json.encode({
      'textQuery': 'chicken wings',
      'locationBias': {
        'circle': {
          'center': {'latitude': lat, 'longitude': lng},
          'radius': radiusMeters.toDouble(),
        },
      },
      'maxResultCount': 20,
    });

    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask':
            'places.id,places.displayName,places.formattedAddress,'
            'places.location,places.rating,places.userRatingCount,'
            'places.currentOpeningHours,places.photos',
      },
      body: body,
    );

    if (res.statusCode != 200) return [];
    final data = json.decode(res.body);
    final results = data['places'] as List<dynamic>? ?? [];

    return results.map((r) {
      final loc = r['location'];
      final photos = r['photos'] as List<dynamic>?;
      return NearbyRestaurant(
        placeId: r['id'] as String? ?? '',
        name: (r['displayName']?['text']) as String? ?? '',
        address: r['formattedAddress'] as String? ?? '',
        lat: (loc?['latitude'] as num?)?.toDouble() ?? 0,
        lng: (loc?['longitude'] as num?)?.toDouble() ?? 0,
        rating: (r['rating'] as num?)?.toDouble(),
        totalRatings: r['userRatingCount'] as int?,
        isOpen: r['currentOpeningHours']?['openNow'] == true,
        photoRef: photos != null && photos.isNotEmpty
            ? photos[0]['name'] as String?
            : null,
      );
    }).toList();
  }

  /// Build a photo URL from a Places (New) photo resource name.
  String photoUrl(String photoRef, {int maxWidth = 400}) {
    return 'https://places.googleapis.com/v1/$photoRef/media'
        '?maxWidthPx=$maxWidth'
        '&key=$_apiKey';
  }
}
