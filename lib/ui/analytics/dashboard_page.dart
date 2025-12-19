import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

import '../../app_theme.dart';
import '../../main.dart';
import '../../core/models/record_filter.dart';
import '../../core/services/detection_storage_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  RecordFilter _selectedFilter = RecordFilter.all;
  bool _showErrorsOnly = false;

  @override
  Widget build(BuildContext context) {
    final storage = DetectionStorageService.instance;
    final totalDetections = storage.getTotalDetections(_selectedFilter);
    final accuracyPercent = (storage.getAccuracy(_selectedFilter) * 100)
        .toStringAsFixed(1);

    final perClassCounts = storage.getDetectionsPerClass(_selectedFilter);
    final classNames = AppColors.classNames;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card with summary
          FadeInDown(
            duration: const Duration(milliseconds: 500),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2D3748), // Military dark gray
                    Color(0xFF4A5568), // Military medium gray
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF718096), // Military light gray
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 10,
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
                          color: const Color(
                            0xFF4A5568,
                          ), // Military medium gray
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(
                              0xFF718096,
                            ), // Military light gray
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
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
                              'TACTICAL ANALYTICS',
                              style: GoogleFonts.orbitron(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              'MISSION PERFORMANCE OVERVIEW',
                              style: GoogleFonts.orbitron(
                                fontSize: 10,
                                color: const Color(0xFF90CDF4), // Tactical blue
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label: 'Total',
                          value: '$totalDetections',
                          icon: Icons.history,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: const Color(0xFF718096), // Military light gray
                      ),
                      Expanded(
                        child: _MiniStat(
                          label: 'Accuracy',
                          value: totalDetections == 0
                              ? '--'
                              : '$accuracyPercent%',
                          icon: Icons.trending_up,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Filter dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF718096), // Military light gray
                width: 1.5,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<RecordFilter>(
                value: _selectedFilter,
                isDense: true,
                icon: const Icon(
                  Icons.filter_list,
                  size: 20,
                  color: Color(0xFF90CDF4),
                ),
                items: RecordFilter.values.map((filter) {
                  return DropdownMenuItem(
                    value: filter,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getFilterIcon(filter),
                          size: 16,
                          color: _getFilterColor(filter),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          filter.label.toUpperCase(),
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (filter) {
                  if (filter != null) {
                    setState(() => _selectedFilter = filter);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Errors-only toggle
          Row(
            children: [
              Text(
                'SHOW ERRORS ONLY',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _showErrorsOnly,
                activeThumbColor: Colors.red,
                onChanged: (value) {
                  setState(() => _showErrorsOnly = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Stats row 1
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Total Detections',
                  value: '$totalDetections',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: _showErrorsOnly ? 'Total Errors' : 'Overall Accuracy',
                  value: totalDetections == 0
                      ? '--'
                      : _showErrorsOnly
                      ? '${storage.getIncorrectPredictions(_selectedFilter)}'
                      : '$accuracyPercent%',
                  valueColor: _showErrorsOnly ? Colors.red : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Stats row 2: Verification rate + Error rate
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Verification Rate',
                  value: totalDetections == 0
                      ? '--'
                      : '${(storage.getVerificationRate(_selectedFilter) * 100).toStringAsFixed(1)}%',
                  valueColor: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Error Rate',
                  value: totalDetections == 0
                      ? '--'
                      : '${(storage.getErrorRate(_selectedFilter) * 100).toStringAsFixed(1)}%',
                  valueColor: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Line + Bar Chart: Detections/Errors (bars) + Accuracy/ErrorRate (line)
          _DailyStatsChart(
            stats: _showErrorsOnly
                ? storage.getDailyErrorStats(7, _selectedFilter)
                : storage.getDailyStats(7, _selectedFilter),
            isErrorMode: _showErrorsOnly,
          ),
          const SizedBox(height: 16),
          Text(
            _showErrorsOnly ? 'CHALLENGING TARGETS' : 'PERFORMANCE BY FIREARM',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF718096), // Military light gray
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _showErrorsOnly
                  ? _buildHardestJerseysList(storage)
                  : _buildPerClassList(storage, perClassCounts, classNames),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFilterIcon(RecordFilter filter) {
    switch (filter) {
      case RecordFilter.all:
        return Icons.list;
      case RecordFilter.verified:
        return Icons.check_circle;
      case RecordFilter.notVerified:
        return Icons.pending;
    }
  }

  Color _getFilterColor(RecordFilter filter) {
    switch (filter) {
      case RecordFilter.all:
        return AppColors.primaryOlive;
      case RecordFilter.verified:
        return Colors.green;
      case RecordFilter.notVerified:
        return Colors.orange;
    }
  }

  Widget _buildPerClassList(
    DetectionStorageService storage,
    Map<int, int> perClassCounts,
    List<String> classNames,
  ) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: classNames.length,
      separatorBuilder: (_, __) => const Divider(
        height: 16,
        thickness: 1,
        color: Color(0xFF718096), // Military light gray
      ),
      itemBuilder: (context, index) {
        final name = classNames[index];
        final count = perClassCounts[index] ?? 0;
        final acc = storage.getAccuracyForClass(index, _selectedFilter) * 100;
        final accText = count == 0 ? '--' : '${acc.toStringAsFixed(1)}%';

        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF718096), // Military light gray
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: AppColors
                        .classColors[index % AppColors.classColors.length],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'DETECTIONS: $count',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'ACCURACY',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      accText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHardestJerseysList(DetectionStorageService storage) {
    final hardest = storage.getHardestClasses(
      _selectedFilter,
      AppColors.classNames.length,
    );
    final classNames = AppColors.classNames;

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: hardest.length,
      separatorBuilder: (_, __) => const Divider(
        height: 16,
        thickness: 1,
        color: Color(0xFF718096), // Military light gray
      ),
      itemBuilder: (context, index) {
        final stat = hardest[index];
        final name = classNames[stat.classIndex];
        final accText = stat.accuracy < 0
            ? 'No data'
            : '${(stat.accuracy * 100).toStringAsFixed(1)}%';
        final isStruggling = stat.accuracy >= 0 && stat.accuracy < 0.7;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF718096), // Military light gray
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Rank badge
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < 3 && stat.accuracy >= 0
                        ? Colors.red.withValues(alpha: 0.15)
                        : AppColors.textSecondary.withValues(alpha: 0.1),
                    border: Border.all(
                      color: index < 3 && stat.accuracy >= 0
                          ? Colors.red
                          : AppColors.textSecondary,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: index < 3 && stat.accuracy >= 0
                            ? Colors.red
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 10,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color:
                        AppColors.classColors[stat.classIndex %
                            AppColors.classColors.length],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ERRORS: ${stat.errorCount} / ${stat.sampleCount} SAMPLES',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'ACCURACY',
                      style: TextStyle(
                        fontSize: 10,
                        color: isStruggling
                            ? Colors.red
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      accText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isStruggling
                            ? Colors.red
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, this.valueColor});

  final String title;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final isDark = MyApp.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF718096), // Military light gray
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.orbitron(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color:
                  valueColor ??
                  (isDark ? AppColors.textOnDark : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mini stat widget for the header card
class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF4A5568), // Military medium gray
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF718096), // Military light gray
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF90CDF4), // Tactical blue
            size: 18,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.orbitron(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.orbitron(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Line + Bar combo chart showing daily detections (bars) and accuracy (line).
class _DailyStatsChart extends StatelessWidget {
  const _DailyStatsChart({required this.stats, this.isErrorMode = false});

  final List<DailyStats> stats;
  final bool isErrorMode;

  @override
  Widget build(BuildContext context) {
    final hasData = stats.any((s) => s.detectionCount > 0);
    final maxCount = stats.map((s) => s.detectionCount).reduce(max).toDouble();
    final maxY = maxCount == 0 ? 10.0 : (maxCount * 1.2).ceilToDouble();

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF718096), // Military light gray
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isErrorMode
                    ? 'DAILY MISSION ERRORS'
                    : 'DAILY TACTICAL ACTIVITY',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              _LegendItem(
                color: isErrorMode ? Colors.red : AppColors.primaryOlive,
                label: isErrorMode ? 'MISSION ERRORS' : 'TARGET DETECTED',
              ),
              const SizedBox(width: 12),
              _LegendItem(
                color: isErrorMode ? Colors.orange : Colors.green,
                label: isErrorMode ? 'ERROR RATE' : 'HIT RATIO',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: hasData
                ? BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final stat = stats[group.x.toInt()];
                            if (isErrorMode) {
                              final errorRate = (stat.avgConfidence * 100)
                                  .toStringAsFixed(1);
                              return BarTooltipItem(
                                '${_formatDate(stat.date)}\n'
                                'Errors: ${stat.detectionCount}\n'
                                'Error Rate: $errorRate%',
                                const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              );
                            }
                            final accPercent = (stat.accuracy * 100)
                                .toStringAsFixed(1);
                            return BarTooltipItem(
                              '${_formatDate(stat.date)}\n'
                              'Detections: ${stat.detectionCount}\n'
                              'Accuracy: $accPercent%',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= stats.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _shortDate(stats[index].date),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            getTitlesWidget: (value, meta) {
                              if (value == meta.max || value == meta.min) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              // Map from bar scale back to percentage
                              final percent = (value / maxY) * 100;
                              if (percent < 0 ||
                                  percent > 100 ||
                                  value == meta.max ||
                                  value == meta.min) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                '${percent.toInt()}%',
                                style: TextStyle(
                                  color: isErrorMode
                                      ? Colors.orange
                                      : Colors.green,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppColors.textSecondary.withValues(alpha: 0.1),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: _buildBarGroups(maxY),
                      extraLinesData: ExtraLinesData(
                        extraLinesOnTop: true,
                        horizontalLines: [],
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      'No data for the last 7 days',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
          ),
          // Accuracy line overlay using CustomPaint
          if (hasData)
            SizedBox(
              height: 0,
              child: CustomPaint(
                painter: _AccuracyLinePainter(
                  stats: stats,
                  maxY: maxY,
                  chartHeight: 120, // Approximate chart height
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(double maxY) {
    final barColor = isErrorMode ? Colors.red : AppColors.primaryOlive;
    final lineColor = isErrorMode ? Colors.orange : Colors.green;

    return List.generate(stats.length, (index) {
      final stat = stats[index];
      // In error mode: avgConfidence holds error rate
      final secondaryValue = isErrorMode ? stat.avgConfidence : stat.accuracy;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: stat.detectionCount.toDouble(),
            color: barColor,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            rodStackItems: [],
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY,
              color: barColor.withValues(alpha: 0.1),
            ),
          ),
          // Secondary metric as a thinner bar
          BarChartRodData(
            toY: secondaryValue * maxY, // Scale to same Y axis
            color: lineColor,
            width: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      );
    });
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _shortDate(DateTime date) {
    return '${date.month}/${date.day}';
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Custom painter for drawing accuracy line (optional overlay).
class _AccuracyLinePainter extends CustomPainter {
  _AccuracyLinePainter({
    required this.stats,
    required this.maxY,
    required this.chartHeight,
  });

  final List<DailyStats> stats;
  final double maxY;
  final double chartHeight;

  @override
  void paint(Canvas canvas, Size size) {
    // This is a placeholder - the accuracy is shown as the green bar
    // In a more complex implementation, you could draw an actual line here
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
