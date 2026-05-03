import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../models/alert_model.dart';
import '../../models/user_model.dart';
import '../services/mock_data_service.dart';
import '../services/firebase_service.dart';

class AppProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  // ─── State ───────────────────────────────────────────────────
  ThemeMode _themeMode = ThemeMode.dark;
  String _locale = 'en';
  UserModel? _currentUser;
  List<AlertModel> _alerts = [];
  bool _isLoading = false;
  int _selectedNavIndex = 0;
  String? _selectedAlertFilter;

  // User location (default: Kochi, Kerala fallback)
  double _userLat = 9.9716;
  double _userLng = 76.2846;
  String _currentRoadName = 'Locating Address...';

  // ─── Getters ─────────────────────────────────────────────────
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String get locale => _locale;
  UserModel? get currentUser => _currentUser;
  List<AlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;
  int get selectedNavIndex => _selectedNavIndex;
  String? get selectedAlertFilter => _selectedAlertFilter;
  double get userLat => _userLat;
  double get userLng => _userLng;
  String get currentRoadName => _currentRoadName;

  List<AlertModel> get activeAlerts =>
      _alerts.where((a) => a.isActive && !a.isExpired).toList();

  List<AlertModel> get filteredAlerts {
    var filtered = activeAlerts;
    if (_selectedAlertFilter != null && _selectedAlertFilter!.isNotEmpty) {
      filtered =
          filtered.where((a) => a.type == _selectedAlertFilter).toList();
    }
    return filtered;
  }

  List<AlertModel> get nearbyAlerts {
    return activeAlerts.where((alert) {
      final distance = MockDataService.calculateDistance(
        _userLat,
        _userLng,
        alert.latitude,
        alert.longitude,
      );
      return distance <= 10; // 10 km radius
    }).toList()
      ..sort((a, b) {
        final distA = MockDataService.calculateDistance(
            _userLat, _userLng, a.latitude, a.longitude);
        final distB = MockDataService.calculateDistance(
            _userLat, _userLng, b.latitude, b.longitude);
        return distA.compareTo(distB);
      });
  }

  int get criticalAlertsCount =>
      activeAlerts.where((a) => a.severity >= 4).length;

  void initialize() {
    _currentUser = MockDataService.getMockUser();
    
    // Initialize with empty alerts
    _alerts = [];
    
    // Try to listen to Firebase, but gracefully handle failures
    try {
      _firebaseService.streamAlerts().listen(
        (updatedAlerts) {
          _alerts = updatedAlerts;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Firebase Stream Error: $error');
          // Error already handled - keep using mock data
        },
      );
    } catch (e) {
      debugPrint('Firebase Initialization Failed: $e');
      // Keep using mock data
    }

    startTracking();
    notifyListeners();
  }

  void addAlert(AlertModel alert) {
    _firebaseService.addAlert(alert);
    // Update local user report count immediately for better UX
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        totalReports: _currentUser!.totalReports + 1,
      );
    }
    // _alerts will update via the firebase stream listener
    notifyListeners();
  }

  Future<void> startTracking() async {
    LocationPermission permission;

    try {
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _currentRoadName = 'Location Permission Denied';
          notifyListeners();
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _currentRoadName = 'Location Blocked in Browser';
        notifyListeners();
        return;
      }

      // Capture initial position with timeout
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 5), onTimeout: () {
        // Fallback if browser hangs (common in emulators)
        return Position(
          longitude: 76.2846, latitude: 9.9716, 
          timestamp: DateTime.now(), accuracy: 0, altitude: 0, 
          heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0
        );
      });
      _updateLocationAndAddress(position);

      // Start continuous tracking stream
      Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 5, // Tighter filter for better UX
        )
      ).listen(
        (Position pos) {
          _updateLocationAndAddress(pos);
        },
        onError: (e) => debugPrint('Position Stream Error: $e'),
      );
    } catch (e) {
      debugPrint('General Location Error: $e');
      _currentRoadName = 'GPS Search Failed';
      notifyListeners();
    }
  }

  Future<void> _updateLocationAndAddress(Position pos) async {
    _userLat = pos.latitude;
    _userLng = pos.longitude;
    
    // Default fallback is the coordinates
    final coords = '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
    
    try {
      // Geocoding can be flaky on web without specific API setup
      List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String road = place.street ?? '';
        String area = place.subLocality ?? place.locality ?? '';
        
        if (road.isNotEmpty && !road.contains('+')) {
          _currentRoadName = area.isNotEmpty ? '$road, $area' : road;
        } else if (area.isNotEmpty) {
          _currentRoadName = area;
        } else {
          _currentRoadName = 'Location: $coords';
        }
      } else {
        _currentRoadName = 'Location: $coords';
      }
    } catch (e) {
      _currentRoadName = 'Position: $coords';
    }
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setLocale(String locale) {
    _locale = locale;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  void setAlertFilter(String? filter) {
    _selectedAlertFilter = filter;
    notifyListeners();
  }

  void setUserLocation(double lat, double lng) {
    _userLat = lat;
    _userLng = lng;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }


  void _checkExpiries() {
    bool changed = false;
    final now = DateTime.now();
    for (int i = 0; i < _alerts.length; i++) {
        final a = _alerts[i];
        if (a.isActive) {
            bool shouldExpire = false;
            // 1. Auto expiry after time limit (e.g. 2 hours)
            final age = now.difference(a.timestamp);
            if (age.inHours >= 2) shouldExpire = true; 
            
            // 2. User Confirmation Auto Expiry: if marked as cleared multiple times
            // i.e. 2 or more "Cleared" verifications and 'Cleared' exceeds 'Still There'
            if (a.downvotes >= 2 && a.downvotes > a.upvotes) {
                shouldExpire = true;
            }

            if (shouldExpire) {
                _alerts[i] = a.copyWith(isActive: false, expiresAt: now);
                changed = true;
            }
        }
    }
    if (changed) notifyListeners();
  }

  void authenticateUser(String name, String email) {
    _currentUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.isNotEmpty ? name : 'User',
      email: email.isNotEmpty ? email : 'user@trafficsense.app',
      trustScore: 0,
      totalReports: 0,
      verifiedReports: 0,
      createdAt: DateTime.now(),
      lastActive: DateTime.now(),
    );
    notifyListeners();
  }

  /// Upvote an alert (Still There)
  void upvoteAlert(String alertId) {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(
        upvotes: _alerts[index].upvotes + 1,
      );
      _checkExpiries();
      notifyListeners();
    }
  }

  /// Downvote an alert (Cleared)
  void downvoteAlert(String alertId) {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(
        downvotes: _alerts[index].downvotes + 1,
      );
      _checkExpiries();
      notifyListeners();
    }
  }

  /// Dismiss / deactivate an alert
  void dismissAlert(String alertId) {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isActive: false);
      notifyListeners();
    }
  }

  /// Refresh mock data
  void refreshAlerts() {
    _isLoading = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 800), () {
      // Intentionally leaving _alerts untouched as we don't want mock data.
      _isLoading = false;
      notifyListeners();
    });
  }

  /// Get distance from user to an alert
  double distanceToAlert(AlertModel alert) {
    return MockDataService.calculateDistance(
      _userLat,
      _userLng,
      alert.latitude,
      alert.longitude,
    );
  }
}
