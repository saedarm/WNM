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

class PlacesService {
  final String _apiKey;
  PlacesService(this._apiKey);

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
}
