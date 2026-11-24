import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';

class CycleComparisonPage extends StatefulWidget {
  final List<Cycle> selectedCycles;

  const CycleComparisonPage({super.key, required this.selectedCycles});

  @override
  State<CycleComparisonPage> createState() => _CycleComparisonPageState();
}

class _CycleComparisonPageState extends State<CycleComparisonPage> {
  // Map: cycleId -> Map<dayNumber, stats>
  Map<int, Map<int, Map<String, double>>> dailyData = {};
  bool isLoading = true;
  int maxDays = 0;

  final List<Color> chartColors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.red,
    Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _loadDailyData();
  }

  Future<void> _loadDailyData() async {
    for (var cycle in widget.selectedCycles) {
      final stats = await IsarService().getHouseStatsForCycle(cycle.id);
      final cycleStart = cycle.startDate;

      Map<int, Map<String, double>> dayStats = {};

      for (var stat in stats) {
        final dayNum = stat.date.difference(cycleStart).inDays + 1;
        if (dayNum < 1) continue;

        if (!dayStats.containsKey(dayNum)) {
          dayStats[dayNum] = {
            'feed': 0,
            'mortality': 0,
            'weight': 0,
            'weightCount': 0,
          };
        }

        if (stat.feedIntake > 0) {
          dayStats[dayNum]!['feed'] =
              (dayStats[dayNum]!['feed'] ?? 0) + stat.feedIntake;
        }
        if (stat.mortality > 0) {
          dayStats[dayNum]!['mortality'] =
              (dayStats[dayNum]!['mortality'] ?? 0) + stat.mortality;
        }
        if (stat.averageWeight != null && stat.averageWeight! > 0) {
          dayStats[dayNum]!['weight'] =
              (dayStats[dayNum]!['weight'] ?? 0) + stat.averageWeight!;
          dayStats[dayNum]!['weightCount'] =
              (dayStats[dayNum]!['weightCount'] ?? 0) + 1;
        }
      }

      // Average weight per day
      dayStats.forEach((day, data) {
        if (data['weightCount']! > 0) {
          data['weight'] = data['weight']! / data['weightCount']!;
        }
      });

      dailyData[cycle.id] = dayStats;

      // Find max days
      for (var day in dayStats.keys) {
        if (day > maxDays) maxDays = day;
      }
    }

    if (mounted) setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مقارنة الدورات (يومياً)'),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildLegend(),
                  const SizedBox(height: 20),

                  _buildChartCard(
                    title: 'النافق اليومي',
                    icon: LucideIcons.skull,
                    chart: _buildLineChart('mortality'),
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),

                  _buildChartCard(
                    title: 'العلف اليومي (كجم)',
                    icon: LucideIcons.wheat,
                    chart: _buildLineChart('feed'),
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),

                  _buildChartCard(
                    title: 'متوسط الوزن (جم)',
                    icon: LucideIcons.scale,
                    chart: _buildLineChart('weight'),
                    color: Colors.green,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLegend() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: widget.selectedCycles.asMap().entries.map((entry) {
        final idx = entry.key;
        final cycle = entry.value;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: chartColors[idx % chartColors.length].withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: chartColors[idx % chartColors.length]),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: chartColors[idx % chartColors.length],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                cycle.name,
                style: TextStyle(
                  color: chartColors[idx % chartColors.length],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChartCard({
    required String title,
    required IconData icon,
    required Widget chart,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'المحور السيني = عمر الدورة بالأيام',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 250, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(String metric) {
    List<LineChartBarData> lines = [];
    double maxY = 0;

    for (int i = 0; i < widget.selectedCycles.length; i++) {
      final cycle = widget.selectedCycles[i];
      final cycleData = dailyData[cycle.id] ?? {};

      List<FlSpot> spots = [];
      for (int day = 1; day <= maxDays; day++) {
        final value = cycleData[day]?[metric] ?? 0;
        spots.add(FlSpot(day.toDouble(), value));
        if (value > maxY) maxY = value;
      }

      lines.add(
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: chartColors[i % chartColors.length],
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3,
                color: chartColors[i % chartColors.length],
                strokeWidth: 1,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: chartColors[i % chartColors.length].withOpacity(0.1),
          ),
        ),
      );
    }

    if (maxY == 0) maxY = 10;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: maxY / 5,
          verticalInterval: maxDays > 10 ? 5 : 1,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.grey[300]!, strokeWidth: 1),
          getDrawingVerticalLine: (value) =>
              FlLine(color: Colors.grey[200]!, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            axisNameWidget: const Text('اليوم', style: TextStyle(fontSize: 10)),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: maxDays > 20 ? 5 : (maxDays > 10 ? 2 : 1),
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!),
        ),
        minX: 1,
        maxX: maxDays.toDouble(),
        minY: 0,
        maxY: maxY * 1.1,
        lineBarsData: lines,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Colors.grey[800]!,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final cycleIdx = lines.indexOf(spot.bar);
                final cycleName = widget.selectedCycles[cycleIdx].name;
                return LineTooltipItem(
                  '$cycleName\nيوم ${spot.x.toInt()}: ${spot.y.toStringAsFixed(1)}',
                  const TextStyle(color: Colors.white, fontSize: 11),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
