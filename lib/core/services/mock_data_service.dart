import 'dart:math';
import '../../models/alert_model.dart';
import '../../models/user_model.dart';

/// Provides mock data for the app when Firebase is not configured.
/// This allows the app to run as a fully functional demo.
class MockDataService {
  static final Random _random = Random();

  // Kerala locations for realistic demo data
  static const List<Map<String, dynamic>> _keralaLocations = [
    {'name': 'MG Road, Kochi', 'lat': 9.9716, 'lng': 76.2846},
    {'name': 'Vytilla Junction, Kochi', 'lat': 9.9694, 'lng': 76.3193},
    {'name': 'Edappally Junction, Kochi', 'lat': 10.0261, 'lng': 76.3125},
    {'name': 'Kalamassery, Kochi', 'lat': 10.0553, 'lng': 76.3222},
    {'name': 'Aluva Bridge, Aluva', 'lat': 10.1004, 'lng': 76.3570},
    {'name': 'Palarivattom, Kochi', 'lat': 10.0070, 'lng': 76.3050},
    {'name': 'Thevara Junction, Kochi', 'lat': 9.9520, 'lng': 76.2980},
    {'name': 'Kakkanad, Kochi', 'lat': 10.0159, 'lng': 76.3419},
    {'name': 'East Fort, Trivandrum', 'lat': 8.4875, 'lng': 76.9525},
    {'name': 'Kesavadasapuram, Trivandrum', 'lat': 8.5118, 'lng': 76.9350},
    {'name': 'Pattom Junction, Trivandrum', 'lat': 8.5281, 'lng': 76.9414},
    {'name': 'Manacaud, Trivandrum', 'lat': 8.4715, 'lng': 76.9609},
    {'name': 'SM Street, Kozhikode', 'lat': 11.2588, 'lng': 75.7804},
    {'name': 'Mavoor Road, Kozhikode', 'lat': 11.2558, 'lng': 75.7935},
    {'name': 'Palayam, Trivandrum', 'lat': 8.5067, 'lng': 76.9558},
    {'name': 'Thrissur Round, Thrissur', 'lat': 10.5276, 'lng': 76.2144},
    {'name': 'Shornur Road, Thrissur', 'lat': 10.5233, 'lng': 76.2088},
    {'name': 'Mannuthy, Thrissur', 'lat': 10.5520, 'lng': 76.2670},
    {'name': 'Kottayam Town, Kottayam', 'lat': 9.5916, 'lng': 76.5222},
    {'name': 'Changanassery, Kottayam', 'lat': 9.4444, 'lng': 76.5391},
  ];

  static const List<String> _alertTypes = [
    'accident',
    'traffic_jam',
    'police',
    'roadblock',
    'construction',
    'flood',
  ];

  static const Map<String, List<String>> _descriptions = {
    'accident': [
      'Two-wheeler collision near the junction',
      'Minor car accident, one lane blocked',
      'Bus and auto collision, heavy congestion',
      'Truck overturned, road partially blocked',
      'Chain collision involving 3 vehicles',
    ],
    'traffic_jam': [
      'Heavy traffic due to peak hours',
      'Traffic crawling, expect 30 min delay',
      'Bumper-to-bumper traffic since morning',
      'Signal failure causing major congestion',
      'Festival crowd causing traffic slowdown',
    ],
    'police': [
      'Police checking vehicles ahead',
      'Document verification checkpoint',
      'Speed trap with radar gun',
      'DUI checkpoint active',
      'Special traffic police deployment',
    ],
    'roadblock': [
      'Road closed for maintenance work',
      'Fallen tree blocking the road',
      'Political rally, road diverted',
      'Water pipeline repair, partial block',
      'VIP movement, temporary road closure',
    ],
    'construction': [
      'Metro construction zone ahead',
      'Bridge repair work in progress',
      'Road widening, single lane open',
      'Flyover construction, detour advised',
      'Pothole repair work ongoing',
    ],
    'flood': [
      'Waterlogging on road after heavy rain',
      'Knee-deep water, avoid this route',
      'Canal overflow affecting traffic',
      'Road submerged, alternative route needed',
      'Flash flood warning, drive carefully',
    ],
  };

  static const List<String> _reporterNames = [
    'Arjun Menon',
    'Priya Nair',
    'Rahul Krishna',
    'Meera Pillai',
    'Anil Kumar',
    'Deepa Mohan',
    'Vishnu Prasad',
    'Lakshmi Devi',
    'Suresh Babu',
    'Kavitha Thomas',
    'Rajesh Varma',
    'Anjali Gopinath',
    'Manoj Kumar',
    'Divya Sree',
    'Sanjay Das',
  ];

  /// Generate the demo user
  static UserModel getMockUser() {
    return UserModel(
      id: 'demo_user_001',
      name: 'Demo User',
      email: 'demo@trafficsense.app',
      trustScore: 72.0,
      totalReports: 23,
      verifiedReports: 18,
      latitude: 9.9716,
      longitude: 76.2846,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      lastActive: DateTime.now(),
      preferredLanguage: 'en',
    );
  }

  /// Generate a list of realistic mock alerts around Kerala
  static List<AlertModel> generateMockAlerts({int count = 15}) {
    final alerts = <AlertModel>[];
    final now = DateTime.now();

    for (int i = 0; i < count; i++) {
      final location = _keralaLocations[i % _keralaLocations.length];
      final type = _alertTypes[_random.nextInt(_alertTypes.length)];
      final descs = _descriptions[type]!;
      final description = descs[_random.nextInt(descs.length)];
      final reporterName =
          _reporterNames[_random.nextInt(_reporterNames.length)];
      final minutesAgo = _random.nextInt(120);
      final trustScore = 30.0 + _random.nextDouble() * 60;

      // Add slight randomization to lat/lng
      final latOffset = (_random.nextDouble() - 0.5) * 0.01;
      final lngOffset = (_random.nextDouble() - 0.5) * 0.01;

      alerts.add(AlertModel(
        id: 'alert_${i.toString().padLeft(3, '0')}',
        type: type,
        description: description,
        latitude: (location['lat'] as double) + latOffset,
        longitude: (location['lng'] as double) + lngOffset,
        locationName: location['name'] as String,
        timestamp: now.subtract(Duration(minutes: minutesAgo)),
        reportedBy: 'user_${_random.nextInt(100)}',
        reporterName: reporterName,
        reporterTrustScore: trustScore,
        upvotes: _random.nextInt(25),
        downvotes: _random.nextInt(5),
        isActive: _random.nextDouble() > 0.15,
        severity: 1 + _random.nextInt(5),
        verifiedBy: List.generate(
          _random.nextInt(4),
          (j) => 'verifier_$j',
        ),
      ));
    }

    // Sort by most recent first
    alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return alerts;
  }

  /// Calculate distance in km between two coordinates (Haversine formula)
  static double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0; // km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * asin(sqrt(a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
}
