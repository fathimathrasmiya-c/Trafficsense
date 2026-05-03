class AlertModel {
  final String id;
  final String type;
  final String description;
  final double latitude;
  final double longitude;
  final String locationName;
  final DateTime timestamp;
  final String reportedBy;
  final String reporterName;
  final double reporterTrustScore;
  final String? imageUrl;
  final int upvotes;
  final int downvotes;
  final bool isActive;
  final int severity; // 1-5
  final List<String> verifiedBy;
  final DateTime? expiresAt;

  AlertModel({
    required this.id,
    required this.type,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.locationName = '',
    required this.timestamp,
    required this.reportedBy,
    this.reporterName = 'Anonymous',
    this.reporterTrustScore = 50.0,
    this.imageUrl,
    this.upvotes = 0,
    this.downvotes = 0,
    this.isActive = true,
    this.severity = 3,
    this.verifiedBy = const [],
    this.expiresAt,
  });

  factory AlertModel.fromFirestore(Map<String, dynamic> map, String id) {
    return AlertModel(
      id: id,
      type: map['type'] ?? 'unknown',
      description: map['description'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      locationName: map['locationName'] ?? '',
      timestamp: _parseDateTime(map['timestamp']),
      reportedBy: map['reportedBy'] ?? '',
      reporterName: map['reporterName'] ?? 'Anonymous',
      reporterTrustScore: (map['reporterTrustScore'] ?? 50.0).toDouble(),
      imageUrl: map['imageUrl'],
      upvotes: map['upvotes'] ?? 0,
      downvotes: map['downvotes'] ?? 0,
      isActive: map['isActive'] ?? true,
      severity: map['severity'] ?? 3,
      verifiedBy: List<String>.from(map['verifiedBy'] ?? []),
      expiresAt: _parseDateTime(map['expiresAt']),
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    // Handle Firestore Timestamp
    try {
      return value.toDate();
    } catch (_) {
      return DateTime.now();
    }
  }

  factory AlertModel.fromMap(Map<String, dynamic> map, String id) {
    return AlertModel.fromFirestore(map, id);
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'locationName': locationName,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'reportedBy': reportedBy,
      'reporterName': reporterName,
      'reporterTrustScore': reporterTrustScore,
      'imageUrl': imageUrl,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'isActive': isActive,
      'severity': severity,
      'verifiedBy': verifiedBy,
      'expiresAt': expiresAt?.millisecondsSinceEpoch,
    };
  }

  AlertModel copyWith({
    String? type,
    String? description,
    double? latitude,
    double? longitude,
    String? locationName,
    String? imageUrl,
    int? upvotes,
    int? downvotes,
    bool? isActive,
    int? severity,
    List<String>? verifiedBy,
    DateTime? expiresAt,
  }) {
    return AlertModel(
      id: id,
      type: type ?? this.type,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      timestamp: timestamp,
      reportedBy: reportedBy,
      reporterName: reporterName,
      reporterTrustScore: reporterTrustScore,
      imageUrl: imageUrl ?? this.imageUrl,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      isActive: isActive ?? this.isActive,
      severity: severity ?? this.severity,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  double get credibilityScore {
    final voteScore = upvotes - downvotes;
    final verificationScore = verifiedBy.length * 10;
    return (reporterTrustScore + voteScore + verificationScore)
        .clamp(0, 100)
        .toDouble();
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  String get typeDisplay {
    switch (type.toLowerCase()) {
      case 'accident':
        return 'Accident';
      case 'traffic_jam':
        return 'Traffic Jam';
      case 'police':
        return 'Police Checkpoint';
      case 'roadblock':
        return 'Roadblock';
      case 'construction':
        return 'Construction';
      case 'flood':
        return 'Flooding';
      default:
        return type;
    }
  }

  String get severityLabel {
    switch (severity) {
      case 1:
        return 'Minor';
      case 2:
        return 'Low';
      case 3:
        return 'Moderate';
      case 4:
        return 'High';
      case 5:
        return 'Critical';
      default:
        return 'Unknown';
    }
  }
}
