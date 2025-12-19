import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Military-themed color palette with tactical styling
/// Using dark grays, olive drab, and tactical blues for a military aesthetic
class AppColors {
  // Primary Military Brand Colors
  // Tactical olive drab as primary color
  static const Color primaryOlive = Color(0xFF556B2F); // Olive Drab
  static const Color primaryGray = Color(0xFF4A5568); // Military Gray
  static const Color accentTan = Color(0xFFD2B48C); // Military Tan
  static const Color accentDigital = Color(0xFF90CDF4); // Tactical Digital Blue
  
  // Military Dark Theme Colors
  static const Color dark = Color(0xFF1A202C); // Dark Military Gray
  static const Color darkSurface = Color(0xFF2D3748); // Military Surface Gray
  static const Color darkCard = Color(0xFF4A5568); // Military Card Gray
  
  // Military Light Theme Colors
  static const Color backgroundLight = Color(0xFFEDF2F7); // Light Military Gray
  static const Color cardBackground = Color(0xFFF7FAFC); // Off-white card background
  static const Color surfaceLight = Color(0xFFE2E8F0); // Light Surface Gray
  
  // Military Text Colors
  static const Color textPrimary = Color(0xFF1A202C); // Dark Military Gray
  static const Color textSecondary = Color(0xFF4A5568); // Medium Military Gray
  static const Color textTertiary = Color(0xFF718096); // Light Military Gray
  static const Color textOnDark = Color(0xFFE2E8F0); // Light Gray for dark backgrounds
  
  // Military Status Colors
  static const Color success = Color(0xFF48BB78); // Military Green
  static const Color warning = Color(0xFFDD6B20); // Military Orange
  static const Color error = Color(0xFFF56565); // Military Red
  static const Color info = Color(0xFF4299E1); // Military Blue

  // Military Themed Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF556B2F), Color(0xFF4A5568), Color(0xFF2D3748)], // Olive to Dark Military Gray
  );
  
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2D3748), Color(0xFF4A5568), Color(0xFF556B2F)], // Dark to Olive Gradient
  );
  
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF48BB78), Color(0xFF556B2F)], // Military Green to Olive
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A202C), Color(0xFF2D3748)], // Dark Military Grays
  );

  // Military Weapon Class Colors
  static const List<Color> classColors = [
    Color(0xFF8B4513), // AK-47 - Saddle Brown (Military Rifles)
    Color(0xFF4A5568), // Delton Sierra 316 - Military Gray
    Color(0xFF556B2F), // FN Minimi M249 - Olive Drab (Military Equipment)
    Color(0xFF2F4F4F), // Glock 17 - Dark Slate Gray (Military Pistols)
    Color(0xFF708090), // H&K MP5 K-PDW - Slate Gray (SMGs)
    Color(0xFF2D3748), // Heckler & Koch HK416 - Dark Military Gray
    Color(0xFF654321), // Model 870 Wingmaster - Dark Brown (Shotguns)
    Color(0xFF4A4A4A), // Remington 700 - Charcoal Gray (Sniper Rifles)
    Color(0xFF505050), // Revolver Smith & Wesson - Gunmetal Gray
    Color(0xFF3B5323), // Steyr AUG - Rifle Green
  ];

  static const List<String> classNames = [
    'AK-47',
    'Delton Sierra 316',
    'FN Minimi M249',
    'Glock 17',
    'H&K MP5 K-PDW',
    'Heckler & Koch HK416',
    'Model 870 Wingmaster',
    'Remington 700',
    'Revolver Smith & Wesson',
    'Steyr AUG',
  ];
}

/// Military-themed shadow configurations
class AppShadows {
  static List<BoxShadow> get small => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get medium => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.03),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get large => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Military-themed text styles using Google Fonts
class AppTextStyles {
  static TextStyle get displayLarge => GoogleFonts.orbitron(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.0,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get displayMedium => GoogleFonts.orbitron(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get headlineLarge => GoogleFonts.orbitron(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get headlineMedium => GoogleFonts.orbitron(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get titleLarge => GoogleFonts.orbitron(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get titleMedium => GoogleFonts.orbitron(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get bodyLarge => GoogleFonts.orbitron(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  
  static TextStyle get bodyMedium => GoogleFonts.orbitron(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
    height: 1.5,
  );
  
  static TextStyle get labelLarge => GoogleFonts.orbitron(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );
  
  static TextStyle get labelMedium => GoogleFonts.orbitron(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );
  
  static TextStyle get caption => GoogleFonts.orbitron(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AppColors.textTertiary,
  );
}

/// Military-themed decorations for cards and containers
class AppDecorations {
  static BoxDecoration get card => BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: AppColors.textTertiary,
      width: 1.0,
    ),
    boxShadow: AppShadows.medium,
  );
  
  static BoxDecoration get cardElevated => BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: AppColors.textSecondary,
      width: 1.5,
    ),
    boxShadow: AppShadows.large,
  );
  
  static BoxDecoration get gradientCard => BoxDecoration(
    gradient: AppColors.heroGradient,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: AppColors.primaryOlive,
      width: 1.0,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.primaryOlive.withValues(alpha: 0.3),
        blurRadius: 15,
        offset: const Offset(0, 4),
      ),
    ],
  );
  
  static BoxDecoration get tacticalCard => BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: AppColors.textTertiary,
      width: 1.0,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.2),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}