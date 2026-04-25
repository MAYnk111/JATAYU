import 'dart:convert';
import 'dart:math';

import 'package:jeev_pulse/firebase_options.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'package:jeev_pulse/models/health_models.dart';

class GooglePlacesService {
  GooglePlacesService({String? apiKey}) : _apiKey = apiKey ?? _defaultPlacesApiKey();

  final String _apiKey;

  static String _defaultPlacesApiKey() {
    const fromEnv = String.fromEnvironment('GOOGLE_PLACES_API_KEY');
    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }
    return DefaultFirebaseOptions.android.apiKey;
  }

  Future<List<Doctor>> searchNearbyDoctors(Position position, {int radiusMeters = 5000}) async {
    final nearbySearchUri = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
      '?location=${position.latitude},${position.longitude}'
      '&radius=$radiusMeters'
      '&type=doctor'
      '&keyword=doctor'
      '&key=$_apiKey',
    );

    final nearbyResponse = await http.get(nearbySearchUri);
    if (nearbyResponse.statusCode != 200) {
      throw Exception('Failed to load nearby doctors');
    }

    final nearbyJson = jsonDecode(nearbyResponse.body) as Map<String, dynamic>;
    final status = nearbyJson['status']?.toString() ?? 'UNKNOWN';
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      throw Exception(nearbyJson['error_message']?.toString() ?? 'Places API error: $status');
    }

    final results = (nearbyJson['results'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final doctors = <Doctor>[];
    for (final result in results) {
      final placeId = result['place_id']?.toString();
      final location = result['geometry']?['location'] as Map<String, dynamic>?;
      final latitude = (location?['lat'] as num?)?.toDouble();
      final longitude = (location?['lng'] as num?)?.toDouble();
      if (placeId == null || latitude == null || longitude == null) {
        continue;
      }

      final details = await _fetchPlaceDetails(placeId);
      final name = details['name']?.toString() ?? result['name']?.toString() ?? 'Doctor';
      final rating = (details['rating'] as num?)?.toDouble() ?? (result['rating'] as num?)?.toDouble() ?? 4.2;
      final phone = details['formatted_phone_number']?.toString() ?? '';
      final vicinity = details['vicinity']?.toString() ?? result['vicinity']?.toString() ?? 'Nearby';
      final distance = _distanceInKilometers(
        position.latitude,
        position.longitude,
        latitude,
        longitude,
      );

      doctors.add(
        Doctor(
          id: placeId,
          name: name,
          specialization: 'Doctor',
          image: '🩺',
          rating: rating,
          isYourDoctor: false,
          phone: phone,
          location: '${distance.toStringAsFixed(1)} km away • $vicinity',
          online: true,
          latitude: latitude,
          longitude: longitude,
        ),
      );
    }

    doctors.sort((a, b) {
      final aDistance = _extractDistance(a.location);
      final bDistance = _extractDistance(b.location);
      return aDistance.compareTo(bDistance);
    });

    return doctors;
  }

  Future<Map<String, dynamic>> _fetchPlaceDetails(String placeId) async {
    final detailsUri = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/details/json'
      '?place_id=$placeId'
      '&fields=name,rating,formatted_phone_number,vicinity,geometry'
      '&key=$_apiKey',
    );

    final response = await http.get(detailsUri);
    if (response.statusCode != 200) {
      return const {};
    }

    final jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
    if (jsonBody['status']?.toString() != 'OK') {
      return const {};
    }

    return (jsonBody['result'] as Map<String, dynamic>?) ?? const {};
  }

  double _distanceInKilometers(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  double _extractDistance(String locationText) {
    final match = RegExp(r'([0-9]+(?:\.[0-9]+)?) km').firstMatch(locationText);
    if (match == null) return double.infinity;
    return double.tryParse(match.group(1) ?? '') ?? double.infinity;
  }
}
