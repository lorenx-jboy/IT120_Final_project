import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app_theme.dart';
import '../../main.dart';
import '../camera/camera_detection_page.dart';

class ClassSelectionPage extends StatefulWidget {
  const ClassSelectionPage({super.key});

  @override
  State<ClassSelectionPage> createState() => _ClassSelectionPageState();
}

class _ClassSelectionPageState extends State<ClassSelectionPage> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final classes = AppColors.classNames;
    final isDark = MyApp.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          FadeInDown(
            duration: const Duration(milliseconds: 500),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryOlive,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryOlive.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.gps_fixed_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SELECT A FIREARM',
                              style: GoogleFonts.orbitron(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'CHOOSE A CLASS TO BEGIN DETECTION',
                              style: GoogleFonts.orbitron(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.8),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${classes.length} FIREARMS AVAILABLE',
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Grid of firearms
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3.5 / 4,
              ),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final name = classes[index];
                final color = AppColors.classColors[
                    index % AppColors.classColors.length];

                return FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  delay: Duration(milliseconds: 50 * index),
                  child: _FirearmCard(
                    name: name,
                    color: color,
                    index: index,
                    isHovered: _hoveredIndex == index,
                    isDark: isDark,
                    onHover: (hovering) {
                      setState(() {
                        _hoveredIndex = hovering ? index : null;
                      });
                    },
                    onTap: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  CameraDetectionPage(
                            selectedClassIndex: index,
                            selectedClassName: name,
                          ),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          transitionDuration:
                              const Duration(milliseconds: 300),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper method to build firearm image with proper filename mapping
Widget _buildFirearmImage(String className) {
  // Create a map of class names to their actual file names
  final fileNameMap = <String, String>{
    'AK-47': 'AK-47.jpg',
    'Delton Sierra 316': 'Delton Sierra 316H 5.56mm Semi.png',
    'FN Minimi M249': 'FN Minimi_M249 light machine gun.png',
    'Glock 17': 'Glock-17.png',
    'H&K MP5 K-PDW': 'H&K MP5 K-PDW _ Umarex USA.png',
    'Heckler & Koch HK416': 'Heckler & Koch H&K HK416 A5 Sportsline.png',
    'Model 870 Wingmaster': 'Model 870 Wingmaster _ Remington.png',
    'Remington 700': 'Remington 700.png',
    'Revolver Smith & Wesson': 'Revolver — Smith & Wesson Model 10.png',
    'Steyr AUG': 'Steyr AUG.png',
  };

  final fileName = fileNameMap[className];
  
  if (fileName == null) {
    return const Icon(
      Icons.image_not_supported,
      color: Colors.white,
      size: 32,
    );
  }

  // Use a constrained box to prevent overflow issues with images
  return ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: 60,
      maxHeight: 60,
    ),
    child: Image.asset(
      'assets/images/$fileName',
      width: 60,
      height: 60,
      fit: BoxFit.contain, // Changed to contain to avoid distortion
      errorBuilder: (context, error, stackTrace) {
        // Fallback to icon if image fails to load
        return const Icon(
          Icons.image_not_supported,
          color: Colors.white,
          size: 32,
        );
      },
    ),
  );
}

class _FirearmCard extends StatelessWidget {
  final String name;
  final Color color;
  final int index;
  final bool isHovered;
  final bool isDark;
  final Function(bool) onHover;
  final VoidCallback onTap;

  const _FirearmCard({
    required this.name,
    required this.color,
    required this.index,
    required this.isHovered,
    required this.isDark,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,

          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : AppShadows.medium,
            border: Border.all(
              color: isHovered
                  ? color
                  : AppColors.textTertiary,
              width: isHovered ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Color header with gradient
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        color.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background pattern
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      // Center icon
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _buildFirearmImage(name),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'CLASS ${index + 1}',
                                style: GoogleFonts.orbitron(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Name and action area
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Constrain the text to prevent overflow
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 40),
                        child: Text(
                          name,
                          style: GoogleFonts.orbitron(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.textOnDark
                                : AppColors.textPrimary,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'TAP TO DETECT',
                            style: GoogleFonts.orbitron(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isHovered
                                  ? color
                                  : color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: isHovered
                                  ? Colors.white
                                  : color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
