import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';

enum TimeRange { week, month }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TimeRange _selectedRange = TimeRange.week;
  late DateTime _selectedMonth;
  late final List<DailyLog> _sortedLogs;

  @override
  void initState() {
    //Sort the Logs by date to ensure they are in chronological order
    super.initState();
    _sortedLogs = List<DailyLog>.from(sampleDailyLogs)
      ..sort((a, b) => a.date.compareTo(b.date));

    final latest = _sortedLogs.isNotEmpty
        ? _sortedLogs.last.date
        : DateTime.now();
    _selectedMonth = DateTime(latest.year, latest.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
  }

  //Prepare (x,y) and labels for Water Intake and Sleep Chart
  ({List<FlSpot> waterSpots, List<FlSpot> sleepSpots, List<String> labels})
  _buildChartData() {
    if (_sortedLogs.isEmpty) {
      return (waterSpots: [], sleepSpots: [], labels: []);
    }

    final isWeek = _selectedRange == TimeRange.week;
    final count = isWeek ? 7 : 30;
    final recent = _sortedLogs.length >= count
        ? _sortedLogs.sublist(_sortedLogs.length - count)
        : _sortedLogs;

    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return (
      waterSpots: [
        for (int i = 0; i < recent.length; i++)
          FlSpot(i.toDouble(), recent[i].waterGlasses.toDouble()),
      ],
      sleepSpots: [
        for (int i = 0; i < recent.length; i++)
          FlSpot(i.toDouble(), recent[i].sleepHours),
      ],
      labels: [
        for (final log in recent)
          isWeek
              ? dayNames[log.date.weekday - 1]
              : '${log.date.day}/${log.date.month}',
      ],
    );
  }

  /// Filters logs by _selectedMonth and counts weekly true days (Week 1 - Week 4)
  ({List<int> noSugarCounts, List<int> exerciseCounts})
  _buildBooleanChartData() {
    final monthLogs = _sortedLogs.where(
      (log) =>
          log.date.year == _selectedMonth.year &&
          log.date.month == _selectedMonth.month,
    );

    final noSugarCounts = [0, 0, 0, 0];
    final exerciseCounts = [0, 0, 0, 0];

    for (final log in monthLogs) {
      final weekIndex = ((log.date.day - 1) ~/ 7).clamp(0, 3);
      if (log.isNoSugar) noSugarCounts[weekIndex]++;
      if (log.didExercise) exerciseCounts[weekIndex]++;
    }
    return (noSugarCounts: noSugarCounts, exerciseCounts: exerciseCounts);
  }

  //Draw main screen layout: the toggle button and thrree chart card stacked vertically
  @override
  Widget build(BuildContext context) {
    final chartData = _buildChartData();
    final boolData = _buildBooleanChartData();

    return Scaffold(
      appBar: AppBar(title: const Text('My Life in Progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Week / Month Toggle
          SegmentedButton<TimeRange>(
            segments: const [
              ButtonSegment(value: TimeRange.week, label: Text('Week')),
              ButtonSegment(value: TimeRange.month, label: Text('Month')),
            ],
            selected: {_selectedRange},
            onSelectionChanged: (newSelection) {
              setState(() => _selectedRange = newSelection.first);
            },
          ),
          const SizedBox(height: 20),

          // Water Intake Line Chart
          _MetricLineChartCard(
            title: 'Water Intake',
            unit: 'glasses',
            icon: Icons.water_drop,
            color: Colors.blue,
            maxY: 12,
            spots: chartData.waterSpots,
            labels: chartData.labels,
            range: _selectedRange,
          ),
          const SizedBox(height: 16),

          // Sleep Hours Line Chart
          _MetricLineChartCard(
            title: 'Sleep Hours',
            unit: 'hrs',
            icon: Icons.bedtime,
            color: Colors.indigo,
            maxY: 12,
            spots: chartData.sleepSpots,
            labels: chartData.labels,
            range: _selectedRange,
          ),
          const SizedBox(height: 16),

          // Monthly Boolean Habits Line Chart (Week 1 - Week 4)
          _BooleanBarChartCard(
            selectedMonth: _selectedMonth,
            onPreviousMonth: () => _changeMonth(-1),
            onNextMonth: () => _changeMonth(1),
            noSugarCounts: boolData.noSugarCounts,
            exerciseCounts: boolData.exerciseCounts,
          ),
        ],
      ),
    );
  }
}

class _MetricLineChartCard extends StatelessWidget {
  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final double maxY;
  final List<FlSpot> spots;
  final List<String> labels;
  final TimeRange range;

  const _MetricLineChartCard({
    required this.title,
    required this.unit,
    required this.icon,
    required this.color,
    required this.maxY,
    required this.spots,
    required this.labels,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final avg = spots.isEmpty
        ? 0.0
        : spots.map((s) => s.y).reduce((a, b) => a + b) / spots.length;

    final double xInterval = (range == TimeRange.month && labels.length > 7)
        ? (labels.length / 5).ceilToDouble()
        : 1;

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text(
                  'Avg: ${avg.toStringAsFixed(1)} $unit',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: color, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _StyledLineChart(
              height: 200,
              maxY: maxY,
              yInterval: 3,
              xInterval: xInterval,
              bottomLabels: labels,
              bottomFontSize: 10,
              tooltipText: (spot) {
                final idx = spot.x.toInt();
                final label = (idx >= 0 && idx < labels.length)
                    ? labels[idx]
                    : '';
                return '$label: ${spot.y} $unit';
              },
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: color,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BooleanBarChartCard extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final List<int> noSugarCounts;
  final List<int> exerciseCounts;

  const _BooleanBarChartCard({
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.noSugarCounts,
    required this.exerciseCounts,
  });

  @override
  Widget build(BuildContext context) {
    const monthNames = [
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
    const weekLabels = ['Week 1', 'Week 2', 'Week 3', 'Week 4'];
    const habitNames = ['No Sugar Intake', 'Did Exercise'];

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Weekly Habits',
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: onPreviousMonth,
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: onNextMonth,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 16,
              children: [
                _LegendItem(color: Colors.pinkAccent, label: habitNames[0]),
                _LegendItem(color: Colors.orange, label: habitNames[1]),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: 7,
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final name = habitNames[rodIndex];
                        return BarTooltipItem(
                          '$name: ${rod.toY.toInt()} days',
                          const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}d',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= weekLabels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              weekLabels[idx],
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (int w = 0; w < 4; w++)
                      BarChartGroupData(
                        x: w,
                        barsSpace: 4, // Gap between the two side-by-side bars
                        barRods: [
                          BarChartRodData(
                            toY: noSugarCounts[w].clamp(0, 7).toDouble(),
                            color: Colors.pinkAccent,
                            width: 12,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                          BarChartRodData(
                            toY: exerciseCounts[w].clamp(0, 7).toDouble(),
                            color: Colors.orange,
                            width: 12,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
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
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _StyledLineChart extends StatelessWidget {
  final double height;
  final double maxY;
  final double yInterval;
  final double xInterval;
  final List<String> bottomLabels;
  final double bottomFontSize;
  final String Function(LineBarSpot spot) tooltipText;
  final List<LineChartBarData> lineBarsData;

  const _StyledLineChart({
    required this.height,
    required this.maxY,
    required this.yInterval,
    required this.xInterval,
    required this.bottomLabels,
    this.bottomFontSize = 11,
    required this.tooltipText,
    required this.lineBarsData,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) => touchedSpots
                  .map(
                    (s) => LineTooltipItem(
                      tooltipText(s),
                      const TextStyle(color: Colors.white),
                    ),
                  )
                  .toList(),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: yInterval,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: xInterval,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= bottomLabels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      bottomLabels[idx],
                      style: TextStyle(fontSize: bottomFontSize),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: lineBarsData,
        ),
      ),
    );
  }
}
