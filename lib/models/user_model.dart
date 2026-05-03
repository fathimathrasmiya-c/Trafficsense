class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final double latitude;
  final double longitude;
  final double trustScore;
  final int totalReports;
  final int verifiedReports;
  final DateTime createdAt;
  final DateTime lastActive;
  final String preferredLanguage;
  final bool isDarkMode;
  final List<String> savedRoutes;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.trustScore = 50.0,
    this.totalReports = 0,
    this.verifiedReports = 0,
    required this.createdAt,
    required this.lastActive,
    this.preferredLanguage = 'en',
    this.isDarkMode = false,
    this.savedRoutes = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      trustScore: (map['trustScore'] ?? 50.0).toDouble(),
      totalReports: map['totalReports'] ?? 0,
      verifiedReports: map['verifiedReports'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      lastActive: map['lastActive'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastActive'])
          : DateTime.now(),
      preferredLanguage: map['preferredLanguage'] ?? 'en',
      isDarkMode: map['isDarkMode'] ?? false,
      savedRoutes: List<String>.from(map['savedRoutes'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'trustScore': trustScore,
      'totalReports': totalReports,
      'verifiedReports': verifiedReports,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastActive': lastActive.millisecondsSinceEpoch,
      'preferredLanguage': preferredLanguage,
      'isDarkMode': isDarkMode,
      'savedRoutes': savedRoutes,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    double? latitude,
    double? longitude,
    double? trustScore,
    int? totalReports,
    int? verifiedReports,
    DateTime? lastActive,
    String? preferredLanguage,
    bool? isDarkMode,
    List<String>? savedRoutes,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      trustScore: trustScore ?? this.trustScore,
      totalReports: totalReports ?? this.totalReports,
      verifiedReports: verifiedReports ?? this.verifiedReports,
      createdAt: createdAt,
      lastActive: lastActive ?? this.lastActive,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      savedRoutes: savedRoutes ?? this.savedRoutes,
    );
  }

  String get trustLevel {
    if (trustScore >= 80) return 'Trusted';
    if (trustScore >= 60) return 'Reliable';
    if (trustScore >= 40) return 'Regular';
    if (trustScore >= 20) return 'New';
    return 'Unverified';
  }
}
