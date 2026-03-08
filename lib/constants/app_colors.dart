import 'package:flutter/material.dart';

/// AppColors class provides a central location for all color constants used in the app.
/// This ensures consistency across different screens and components.
class AppColors {
  // Primary dark color for main text and elements
  static const Color primary = Color(0xFF1A1A1A);
  
  // Accent color used for buttons, links, and highlights
  static const Color accent = Color(0xFFE07A5F);
  
  // Secondary accent color for supplementary elements
  static const Color secondaryAccent = Color(0xFF81B29A);
  
  // Light background color for the overall app
  static const Color background = Color(0xFFF8F7F4);
  
  // Surface color for cards and containers
  static const Color surface = Colors.white;
  
  // Variant surface color for different container levels
  static const Color surfaceVariant = Color(0xFFF0EFEB);
  
  // Border color for inputs and dividers
  static const Color border = Color(0xFFEDEDE9);
  
  // Grey color for secondary text descriptions
  static const Color textSecondary = Color(0xFF6B6B6B);
  
  // Light grey for hint text in input fields
  static const Color textHint = Color(0xFF9E9E9E);
  
  // Default icon color
  static const Color iconDefault = Color(0xFF424242);
  
  // Black color used for shadows and overlays
  static const Color shadow = Color(0xFF000000);

  /// A gradient used for header overlays to improve text readability on images.
  static LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [shadow.withOpacity(0.0), shadow.withOpacity(0.15)],
  );
}
