import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand Colors ────────────────────────────────────────────
  static const Color primary = Color(0xFF1A73E8);
  static const Color primaryLight = Color(0xFF4DA3FF);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color secondary = Color(0xFF00C853);
  static const Color accent = Color(0xFFFF6D00);

  // ─── Traffic Status Colors ───────────────────────────────────
  static const Color trafficFree = Color(0xFF00E676);
  static const Color trafficModerate = Color(0xFFFFD600);
  static const Color trafficHeavy = Color(0xFFFF6D00);
  static const Color trafficJam = Color(0xFFFF1744);

  // ─── Alert Type Colors ───────────────────────────────────────
  static const Color alertAccident = Color(0xFFFF1744);
  static const Color alertTrafficJam = Color(0xFFFF6D00);
  static const Color alertPolice = Color(0xFF2979FF);
  static const Color alertRoadblock = Color(0xFFAA00FF);
  static const Color alertConstruction = Color(0xFFFFAB00);
  static const Color alertFlood = Color(0xFF00B0FF);

  // ─── Semantic Colors ─────────────────────────────────────────
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFAB00);
  static const Color danger = Color(0xFFFF1744);
  static const Color info = Color(0xFF2979FF);

  // ─── Light Theme Colors ──────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1A1D26);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color borderLight = Color(0xFFE5E7EB);

  // ─── Dark Theme Colors ───────────────────────────────────────
  static const Color backgroundDark = Color(0xFF0F1117);
  static const Color surfaceDark = Color(0xFF1A1D28);
  static const Color cardDark = Color(0xFF1E2130);
  static const Color textPrimaryDark = Color(0xFFF1F3F5);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color borderDark = Color(0xFF374151);

  // ─── Gradient Presets ────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A73E8), Color(0xFF4DA3FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFFF1744), Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF69F0AE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkOverlay = LinearGradient(
    colors: [Color(0xCC0F1117), Color(0x000F1117)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF1A73E8), Color(0xFF4DA3FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Helper Methods ──────────────────────────────────────────
  static Color alertColor(String type) {
    switch (type.toLowerCase()) {
      case 'accident':
        return alertAccident;
      case 'traffic_jam':
      case 'traffic jam':
        return alertTrafficJam;
      case 'police':
        return alertPolice;
      case 'roadblock':
        return alertRoadblock;
      case 'construction':
        return alertConstruction;
      case 'flood':
        return alertFlood;
      default:
        return info;
    }
  }

  static IconData alertIcon(String type) {
    switch (type.toLowerCase()) {
      case 'accident':
        return Icons.car_crash_rounded;
      case 'traffic_jam':
      case 'traffic jam':
        return Icons.traffic_rounded;
      case 'police':
        return Icons.local_police_rounded;
      case 'roadblock':
        return Icons.block_rounded;
      case 'construction':
        return Icons.construction_rounded;
      case 'flood':
        return Icons.water_rounded;
      default:
        return Icons.warning_amber_rounded;
    }
  }
}
