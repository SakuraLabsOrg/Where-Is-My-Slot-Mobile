import 'package:flutter/material.dart';

/// AppColors defines the 2026 Offer Social Color System.
/// Primary brand identity is centered around vibrant Accent Yellow (#FACC15).
class AppColors {
  // Brand colors (Yellow primary palette)
  static const Color primary = Color(0xFFFACC15);
  static const Color primaryLight = Color(0xFFFDE047);
  static const Color primaryDark = Color(0xFFEAB308);
  static const Color secondary = Color(0xFFEAB308);
  static const Color accentGreen = Color(0xFF22C55E);
  static const Color badgeTeal = Color(0xFF5EEAD4);
  static const Color softPurple = Color(0xFFFEF9C3); // Soft yellow container
  
  // Design System Brand Specific Accents & Gradients
  static const Color accentYellow = Color(0xFFFACC15); // Yellow-400
  static const Color accentYellowDark = Color(0xFFEAB308); // Yellow-500
  static const Color gradientStoryStart = Color(0xFFFACC15);
  static const Color gradientStoryEnd = Color(0xFFEF4444); // Red-500
  static const Color blueAction = Color(0xFF3B82F6); // Blue-500
  static const Color blueNavigation = Color(0xFF2563EB); // Blue-600

  // Status & Feedback Colors
  static const Color errorRed = Color(0xFFEF4444);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color successGreen = Color(0xFF10B981);
  static const Color infoBlue = Color(0xFF3B82F6);

  // Light Mode Colors
  static const Color scaffoldBackground = Color(0xFFF8FAFC); // Clean slate soft bg
  static const Color cardBackground = Color(0xFFFFFFFF);     // #ffffff
  static const Color primaryText = Color(0xFF0F172A);        // Slate-900
  static const Color secondaryText = Color(0xFF64748B);      // Slate-500
  static const Color border = Color(0xFFE2E8F0);             // Slate-200
  static const Color glassBorderLight = Color(0x33FACC15);
  
  // Dark Mode Colors
  static const Color darkBg = Color(0xFF0B0F17);             // Premium dark navy/slate
  static const Color darkCardBackground = Color(0xFF161E2E);  // Glass dark card surface
  static const Color darkPrimaryText = Color(0xFFF8FAFC);    // White text
  static const Color darkSecondaryText = Color(0xFF94A3B8);  // Soft slate gray
  static const Color darkBorder = Color(0xFF26334D);         // Dark border
  static const Color glassBorderDark = Color(0x40FACC15);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentYellow, accentYellowDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentYellowGradient = LinearGradient(
    colors: [accentYellow, accentYellowDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassOverlayGradientLight = LinearGradient(
    colors: [Color(0xCCFFFFFF), Color(0x99FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassOverlayGradientDark = LinearGradient(
    colors: [Color(0xCC161E2E), Color(0x99161E2E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
