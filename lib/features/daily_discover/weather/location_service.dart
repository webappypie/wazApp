// lib/features/daily_discover/weather/location_service.dart
//
// Optional, approximate location for weather. Asked only when the user taps "Use my location" on the
// Weather screen — never at launch or during onboarding. The app declares ACCESS_COARSE_LOCATION only,
// so Android grants an approximate (~city-level) position at most.

import 'package:geolocator/geolocator.dart';

enum LocationOutcome { ok, denied, deniedForever, serviceOff, failed }

class LocationResult {
  const LocationResult(this.outcome, {this.lat, this.lon});
  final LocationOutcome outcome;
  final double? lat;
  final double? lon;
}

abstract class LocationService {
  Future<LocationResult> approximatePosition();
  Future<void> openSettings();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationResult> approximatePosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return const LocationResult(LocationOutcome.serviceOff);
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.deniedForever) return const LocationResult(LocationOutcome.deniedForever);
      if (perm == LocationPermission.denied || perm == LocationPermission.unableToDetermine) {
        return const LocationResult(LocationOutcome.denied);
      }
      final last = await Geolocator.getLastKnownPosition();
      final pos = last ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
          );
      return LocationResult(LocationOutcome.ok, lat: pos.latitude, lon: pos.longitude);
    } on Exception {
      return const LocationResult(LocationOutcome.failed);
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}

/// Major Indian cities for one-tap selection without typing or location access (coordinates are city centres).
const List<(String, String, double, double)> kIndianCities = [
  ('New Delhi', 'Delhi', 28.614, 77.209),
  ('Mumbai', 'Maharashtra', 19.076, 72.878),
  ('Bengaluru', 'Karnataka', 12.972, 77.594),
  ('Hyderabad', 'Telangana', 17.385, 78.487),
  ('Chennai', 'Tamil Nadu', 13.083, 80.270),
  ('Kolkata', 'West Bengal', 22.573, 88.364),
  ('Pune', 'Maharashtra', 18.520, 73.856),
  ('Ahmedabad', 'Gujarat', 23.023, 72.571),
  ('Jaipur', 'Rajasthan', 26.912, 75.787),
  ('Lucknow', 'Uttar Pradesh', 26.847, 80.947),
  ('Patna', 'Bihar', 25.594, 85.138),
  ('Bhopal', 'Madhya Pradesh', 23.260, 77.413),
  ('Indore', 'Madhya Pradesh', 22.720, 75.858),
  ('Chandigarh', 'Chandigarh', 30.733, 76.779),
  ('Kochi', 'Kerala', 9.931, 76.267),
  ('Thiruvananthapuram', 'Kerala', 8.524, 76.937),
  ('Guwahati', 'Assam', 26.144, 91.736),
  ('Bhubaneswar', 'Odisha', 20.296, 85.825),
  ('Ranchi', 'Jharkhand', 23.344, 85.310),
  ('Surat', 'Gujarat', 21.170, 72.831),
  ('Nagpur', 'Maharashtra', 21.146, 79.088),
  ('Varanasi', 'Uttar Pradesh', 25.318, 82.974),
  ('Amritsar', 'Punjab', 31.634, 74.872),
  ('Dehradun', 'Uttarakhand', 30.317, 78.032),
  ('Srinagar', 'Jammu & Kashmir', 34.084, 74.797),
  ('Visakhapatnam', 'Andhra Pradesh', 17.687, 83.218),
  ('Coimbatore', 'Tamil Nadu', 11.017, 76.956),
  ('Goa (Panaji)', 'Goa', 15.491, 73.828),
];
