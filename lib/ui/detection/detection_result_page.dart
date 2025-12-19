import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app_theme.dart';
import '../../main.dart';
import '../../core/services/detection_storage_service.dart';
import '../analytics/confusion_matrix_page.dart';

class DetectionResultPage extends StatefulWidget {
  const DetectionResultPage({
    super.key,
    this.detectedClassName = 'AK-47',
    this.confidence = 0.0,
    this.scores,
    this.recordId,
  });

  final String detectedClassName;
  final double confidence;
  final List<double>? scores;
  final String? recordId;

  @override
  State<DetectionResultPage> createState() => _DetectionResultPageState();
}

class _DetectionResultPageState extends State<DetectionResultPage> {
  bool _isVerified = false;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _checkIfVerified();
  }

  void _checkIfVerified() {
    if (widget.recordId != null) {
      final record = DetectionStorageService.instance.getRecordById(widget.recordId!);
      if (record != null && record.isVerified) {
        setState(() => _isVerified = true);
      }
    }
  }

  Future<void> _verifyDetection() async {
    if (widget.recordId == null || _isVerified || _isVerifying) return;

    setState(() => _isVerifying = true);

    final success = await DetectionStorageService.instance.verifyRecord(widget.recordId!);

    if (mounted) {
      setState(() {
        _isVerifying = false;
        _isVerified = success;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Detection confirmed!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MyApp.isDarkMode(context);
    final confidenceColor = _getConfidenceColor(widget.confidence);

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.cardBackground,
        foregroundColor: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'DETECTION RESULT',
          style: GoogleFonts.orbitron(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main result card
            FadeInDown(
              duration: const Duration(milliseconds: 500),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppShadows.glow(AppColors.primaryOlive),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DETECTED CLASS',
                          style: GoogleFonts.orbitron(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.8),
                            letterSpacing: 1.2,
                          ),
                        ),
                        if (_isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.success.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.success,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'VERIFIED',
                                  style: GoogleFonts.orbitron(
                                    fontSize: 11,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.detectedClassName,
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Confidence meter
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CONFIDENCE',
                                style: GoogleFonts.orbitron(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 1000),
                                curve: Curves.easeOutCubic,
                                tween: Tween(begin: 0, end: widget.confidence / 100),
                                builder: (context, value, child) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: value,
                                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        confidenceColor,
                                      ),
                                      minHeight: 10,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0, end: widget.confidence),
                          builder: (context, value, child) {
                            return Text(
                              '${value.toStringAsFixed(1)}%',
                              style: GoogleFonts.inter(
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Class Probabilities section
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Text(
                'Class Probabilities',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Probability bars
            ...List.generate(AppColors.classNames.length, (index) {
              final color = AppColors.classColors[index];
              final className = AppColors.classNames[index];
              final score = (widget.scores != null && index < widget.scores!.length)
                  ? widget.scores![index]
                  : 0.0;
              final scorePercent = (score * 100).toStringAsFixed(1);
              final isTop = className == widget.detectedClassName;

              return FadeInUp(
                delay: Duration(milliseconds: 300 + (index * 50)),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: isTop
                        ? Border.all(color: color, width: 2)
                        : null,
                    boxShadow: isTop ? AppShadows.glow(color) : AppShadows.small,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Constrain the text width to prevent overflow
                                Expanded(
                                  child: Text(
                                    className,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
                                      color: isDark
                                          ? AppColors.textOnDark
                                          : AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isTop)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'TOP',
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TweenAnimationBuilder<double>(
                              duration: Duration(milliseconds: 800 + (index * 50)),
                              curve: Curves.easeOutCubic,
                              tween: Tween(begin: 0, end: score.clamp(0.0, 1.0)),
                              builder: (context, value, child) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: value,
                                    backgroundColor: isDark
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : AppColors.surfaceLight,
                                    valueColor: AlwaysStoppedAnimation<Color>(color),
                                    minHeight: 6,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$scorePercent%',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isTop
                              ? color
                              : (isDark ? AppColors.textOnDark : AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            // Action buttons
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      label: _isVerified ? 'Confirmed' : 'Confirm Result',
                      icon: _isVerified ? Icons.check_circle : Icons.verified_outlined,
                      isPrimary: true,
                      isLoading: _isVerifying,
                      isDisabled: _isVerified || _isVerifying || widget.recordId == null,
                      onPressed: _verifyDetection,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      label: 'Retake',
                      icon: Icons.camera_alt_outlined,
                      isPrimary: false,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FadeInUp(
              delay: const Duration(milliseconds: 700),
              child: _buildActionButton(
                label: 'View Confusion Matrix',
                icon: Icons.grid_on_rounded,
                isPrimary: false,
                fullWidth: true,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ConfusionMatrixPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 80) return AppColors.success;
    if (confidence >= 60) return AppColors.warning;
    return AppColors.error;
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onPressed,
    bool isLoading = false,
    bool isDisabled = false,
    bool fullWidth = false,
  }) {
    final isDark = MyApp.isDarkMode(context);
    
    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          gradient: isPrimary && !isDisabled ? AppColors.primaryGradient : null,
          color: isPrimary
              ? (isDisabled ? AppColors.textSecondary.withValues(alpha: 0.3) : null)
              : (isDark ? AppColors.darkCard : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(14),
          boxShadow: isPrimary && !isDisabled
              ? AppShadows.glow(AppColors.primaryGray)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: isPrimary ? Colors.white : AppColors.primaryOlive,
                ),
              )
            else
              Icon(
                icon,
                size: 18,
                color: isPrimary
                    ? Colors.white
                    : (isDark ? AppColors.textOnDark : AppColors.textPrimary),
              ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isPrimary
                    ? Colors.white
                    : (isDark ? AppColors.textOnDark : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
