import 'dart:math';
import 'package:geolocator/geolocator.dart';

class DetectedLocation {
  final double lat;
  final double lng;
  final String city;

  const DetectedLocation({
    required this.lat,
    required this.lng,
    required this.city,
  });
}

/// خدمة تحديد الموقع الحقيقي وأقرب محافظة يمنية عبر GPS
class LocationService {
  static const Map<String, List<double>> _yemenCities = {
    'عدن': [12.7855, 45.0187],
    'حضرموت - المكلا': [14.5425, 49.1242],
    'حضرموت - سيئون': [15.9430, 48.7873],
    'صنعاء': [15.3694, 44.1910],
    'تعز': [13.5795, 44.0209],
    'إب': [13.9759, 44.1709],
    'لحج': [13.0567, 44.8819],
    'الضالع': [13.6957, 44.7314],
  };

  static Future<DetectedLocation?> detectUserCity() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final nearest = findNearestCity(pos.latitude, pos.longitude);
    return DetectedLocation(
      lat: pos.latitude,
      lng: pos.longitude,
      city: nearest,
    );
  }

  static String findNearestCity(double lat, double lng) {
    String bestCity = 'عدن';
    double bestDist = double.infinity;

    _yemenCities.forEach((city, coords) {
      final d = _haversineKm(lat, lng, coords[0], coords[1]);
      if (d < bestDist) {
        bestDist = d;
        bestCity = city;
      }
    });
    return bestCity;
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180.0;
    final dLon = (lon2 - lon1) * pi / 180.0;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180.0) *
            cos(lat2 * pi / 180.0) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }
}
