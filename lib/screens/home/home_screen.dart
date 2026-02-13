import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/user/user_bloc.dart';
import '../../core/utils/bmi_calculator.dart';
import '../../models/user_profile.dart';

double _chartMinY(List<WeightEntry> entries) {
  if (entries.isEmpty) return 0;
  final minW = entries.map((e) => e.weightKg).reduce((a, b) => a < b ? a : b);
  return ((minW - 5).clamp(0.0, double.infinity)).toDouble();
}

double _chartMaxY(List<WeightEntry> entries) {
  if (entries.isEmpty) return 100;
  final maxW = entries.map((e) => e.weightKg).reduce((a, b) => a > b ? a : b);
  return (maxW + 5).toDouble();
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, userState) {
        if (userState is! UserProfilesLoaded) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final profile = userState.currentProfile;
        final bmi = profile.bmi;
        final category = BMICalculator.getCategory(bmi);

        return Scaffold(
          appBar: AppBar(
            title: Text('Hi, ${profile.name.split(' ').first}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.people_outline),
                onPressed: () => context.push('/profiles'),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  context.read<AuthBloc>().add(const AuthLogout());
                  context.go('/login');
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BMICard(bmi: bmi, category: category, profile: profile),
                const SizedBox(height: 24),
                _WeightHistoryCard(profile: profile),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BMICard extends StatelessWidget {
  final double bmi;
  final String category;
  final UserProfile profile;

  const _BMICard({
    required this.bmi,
    required this.category,
    required this.profile,
  });

  Color get _categoryColor {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Your BMI',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              bmi.toStringAsFixed(1),
              style: GoogleFonts.poppins(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: _categoryColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _categoryColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: _categoryColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statChip(
                  context,
                  'Weight',
                  '${profile.weightKg.toStringAsFixed(1)} kg',
                ),
                _statChip(
                  context,
                  'Height',
                  '${(profile.heightM * 100).toStringAsFixed(0)} cm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _WeightHistoryCard extends StatelessWidget {
  final UserProfile profile;

  const _WeightHistoryCard({required this.profile});

  /// Healthy weight range (BMI 18.5–25) based on height
  (double, double) _healthyWeightRange() {
    final h = profile.heightM;
    final minKg = 18.5 * h * h;
    final maxKg = 25.0 * h * h;
    return (minKg, maxKg);
  }

  /// Health status based on current BMI and trend
  ({String label, Color color, IconData icon}) _healthStatus(List<WeightEntry> entries) {
    final bmi = profile.bmi;
    final (minKg, maxKg) = _healthyWeightRange();
    final isHealthy = bmi >= 18.5 && bmi < 25;

    if (isHealthy) {
      return (label: 'Healthy', color: Colors.green, icon: Icons.check_circle);
    }
    if (entries.length >= 2) {
      final first = entries.first.weightKg;
      final last = entries.last.weightKg;
      final trendingDown = last < first;
      final wasOver = first > maxKg;
      final wasUnder = first < minKg;
      if (wasOver && trendingDown) {
        return (label: 'Improving', color: Colors.teal, icon: Icons.trending_down);
      }
      if (wasUnder && !trendingDown) {
        return (label: 'Improving', color: Colors.teal, icon: Icons.trending_up);
      }
    }
    if (bmi < 18.5) {
      return (label: 'Underweight', color: Colors.blue, icon: Icons.warning_amber);
    }
    return (label: 'Needs Attention', color: Colors.orange, icon: Icons.warning);
  }

  Color _pointColor(double weightKg) {
    final bmi = BMICalculator.calculate(weightKg, profile.heightM);
    if (bmi >= 18.5 && bmi < 25) return Colors.green;
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final entries = profile.weightHistory
        .where((e) => e.date.isAfter(weekAgo) || e.date.isAtSameMomentAs(weekAgo))
        .toList();
    entries.sort((a, b) => a.date.compareTo(b.date));

    if (entries.isEmpty) {
      entries.add(WeightEntry(date: now, weightKg: profile.weightKg));
    }

    final range = _healthyWeightRange();
    final healthyMin = range.$1.toDouble();
    final healthyMax = range.$2.toDouble();
    final status = _healthStatus(entries);
    final minY = _chartMinY(entries).toDouble();
    final maxY = _chartMaxY(entries).toDouble();
    final maxX = (entries.length - 1).toDouble() < 1 ? 1.0 : (entries.length - 1).toDouble();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Weight History (Past Week)',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: status.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: status.color, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(status.icon, size: 18, color: status.color),
                      const SizedBox(width: 6),
                      Text(
                        status.label,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: status.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Healthy range: ${healthyMin.toStringAsFixed(1)}–${healthyMax.toStringAsFixed(1)} kg',
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    drawHorizontalLine: true,
                    horizontalInterval: (maxY - minY) / 4.0,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey.shade300,
                      strokeWidth: 1,
                    ),
                    getDrawingVerticalLine: (value) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: (maxY - minY) / 4.0,
                        getTitlesWidget: (v, meta) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            v.toStringAsFixed(1),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i >= 0 && i < entries.length) {
                            final d = entries[i].date;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${d.day}/${d.month}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      left: BorderSide(color: Colors.grey.shade300),
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  minX: 0.0,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: entries
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value.weightKg))
                          .toList(),
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: status.color,
                      barWidth: 3.5,
                      isStrokeCapRound: true,
                      isStrokeJoinRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                          radius: 6,
                          color: _pointColor(entries[index].weightKg),
                          strokeWidth: 2.5,
                          strokeColor: Colors.white,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            status.color.withValues(alpha: 0.4),
                            status.color.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                    ),
                    if (healthyMin >= minY && healthyMin <= maxY)
                      LineChartBarData(
                        spots: [
                          FlSpot(0.0, healthyMin),
                          FlSpot(maxX, healthyMin),
                        ],
                        isCurved: false,
                        barWidth: 1.5,
                        color: Colors.green.withValues(alpha: 0.6),
                        dotData: const FlDotData(show: false),
                        dashArray: [5, 5],
                      ),
                    if (healthyMax >= minY && healthyMax <= maxY)
                      LineChartBarData(
                        spots: [
                          FlSpot(0.0, healthyMax),
                          FlSpot(maxX, healthyMax),
                        ],
                        isCurved: false,
                        barWidth: 1.5,
                        color: Colors.green.withValues(alpha: 0.6),
                        dotData: const FlDotData(show: false),
                        dashArray: [5, 5],
                      ),
                  ],
                ),
                duration: const Duration(milliseconds: 350),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _legendDot(Colors.green, 'Healthy'),
                const SizedBox(width: 16),
                _legendDot(Colors.orange, 'Above range'),
                const SizedBox(width: 16),
                _legendDot(Colors.blue, 'Below range'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
