import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF0084FF); // Messenger Blue
  static const Color primaryDark = Color(0xFF006BCC);
  static const Color primaryLight = Color(0xFFE5F4FF);

  // Secondary Colors
  static const Color secondary = Color(0xFF00C853); // Online Green
  static const Color error = Color(0xFFFF3B30); // iOS Red
  static const Color warning = Color(0xFFFFCC00); // iOS Yellow

  // Neutral Colors (Light Mode)
  static const Color backgroundLight = Colors.white;
  static const Color surfaceLight = Color(0xFFF5F5F5);
  static const Color textMainLight = Colors.black;
  static const Color textSecondaryLight = Color(0xFF65676B);
  static const Color dividerLight = Color(0xFFE0E0E0);

  // Neutral Colors (Dark Mode)
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF1C1C1E); // iOS Dark Surface
  static const Color textMainDark = Colors.white;
  static const Color textSecondaryDark = Color(0xFFB0B3B8);
  static const Color dividerDark = Color(0xFF3A3B3C);

  // Chat Bubble Colors
  static const Color bubbleSender = primary;
  static const Color bubbleReceiverLight = Color(0xFFE4E6EB);
  static const Color bubbleReceiverDark = Color(0xFF303030);

  // Specific UI Colors
  static const Color online = Color(0xFF31A24C);
  static const Color offline = Color(0xFFB0B3B8);

  // Navigation Bar
  static const Color navBarBackground = Color(0xFF2A3139);

  // Legacy colors (to be refactored)
  static const blueberry10 = primaryLight;
}
