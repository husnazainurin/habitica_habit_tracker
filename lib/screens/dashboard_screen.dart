import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

import '../services/storage_service.dart';

enum TimeRange { week, month }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _storage = LocalStorage();
  List<DailyLog> _sortedLogs = [];
  List<Habit> _habits = [];
  TimeRange _selectedRange = TimeRange.week;
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    _storage.loadHabit().then((items) => setState(() => _habits = items));
    _storage.loadLog().then((items) {
      if (!mounted) return;
      items.sort((a, b) => a.date.compareTo(b.date));
      setState(() => _sortedLogs = items);
    });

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

  /// Builds daily completed habit counts & labels for the Week/Month overview line chart
  ({List<FlSpot> completionSpots, List<String> labels}) _buildOverviewData() {
    if (_sortedLogs.isEmpty) {
      return (completionSpots: [], labels: []);
    }

    final isWeek = _selectedRange == TimeRange.week;
    final count = isWeek ? 7 : 30;
    final recent = _sortedLogs.length >= count
        ? _sortedLogs.sublist(_sortedLogs.length - count)
        : _sortedLogs;

    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return (
      completionSpots: [
        for (int i = 0; i < recent.length; i++)
          FlSpot(
            i.toDouble(),
            recent[i].habitHistory.where((done) => done).length.toDouble(),
          ),
      ],
      labels: [
        for (final log in recent)
          isWeek
              ? dayNames[log.date.weekday - 1]
              : '${log.date.day}/${log.date.month}',
      ],
    );
  }

  /// Counts how many days habit at [habitIndex] was completed in Week 1-4 of _selectedMonth
  List<int> _buildWeeklyHabitCounts(int habitIndex) {
    final monthLogs = _sortedLogs.where(
      (log) =>
          log.date.year == _selectedMonth.year &&
          log.date.month == _selectedMonth.month,
    );

    final weeklyCounts = [0, 0, 0, 0];

    for (final log in monthLogs) {
      final weekIndex = ((log.date.day - 1) ~/ 7).clamp(0, 3);
      if (habitIndex < log.habitHistory.length &&
          log.habitHistory[habitIndex]) {
        weeklyCounts[weekIndex]++;
      }
    }
    return weeklyCounts;
  }

  /// Counts consecutive days (walking backwards from the latest log) that habit [habitIndex] was true
  int _calculateHabitStreak(int habitIndex) {
    int streak = 0;
    for (final log in _sortedLogs.reversed) {
      if (habitIndex < log.habitHistory.length &&
          log.habitHistory[habitIndex]) {
        streak++;
      } else {
        break; // Streak breaks on the first missed day
      }
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final overviewData = _buildOverviewData();
    final maxHabits = _habits.isEmpty ? 1.0 : _habits.length.toDouble();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'My Life in Progress',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Small daily wins add up',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_graph_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_habits.length} Habits',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Habit Streak Cards at the top
          Row(
            children: [
              const SizedBox(width: 6),
              Text(
                'Current Streaks',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 10),
          SizedBox(
            height: 148,
            child: _habits.isEmpty
                ? Center(
                    child: Text(
                      'No habits yet. Add one in Add/Edit!',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _habits.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final habit = _habits[index];
                      final streak = _calculateHabitStreak(index);
                      return _HabitStreakCard(habit: habit, streak: streak);
                    },
                  ),
          ),
          const SizedBox(height: 20),
          // Week / Month Toggle for Daily Overview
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
          const SizedBox(height: 16),

          // 2. Overall Daily Habits Completed Line Chart
          _OverviewLineChartCard(
            spots: overviewData.completionSpots,
            labels: overviewData.labels,
            maxY: maxHabits,
            range: _selectedRange,
          ),
          const SizedBox(height: 20),

          // 3. Shared Month Selector Header for all Habit Bar Charts
          _MonthSelectorHeader(
            selectedMonth: _selectedMonth,
            onPreviousMonth: () => _changeMonth(-1),
            onNextMonth: () => _changeMonth(1),
          ),
          const SizedBox(height: 12),

          // 4. Dynamic Horizontal Bar Chart Card for EVERY habit in sampleHabits
          for (int h = 0; h < _habits.length; h++) ...[
            _HabitHorizontalBarCard(
              habit: _habits[h],
              weeklyCounts: _buildWeeklyHabitCounts(h),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

/// Top overview card showing how many habits were completed per day
class _OverviewLineChartCard extends StatelessWidget {
  final List<FlSpot> spots;
  final List<String> labels;
  final double maxY;
  final TimeRange range;

  const _OverviewLineChartCard({
    required this.spots,
    required this.labels,
    required this.maxY,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final avg = spots.isEmpty
        ? 0.0
        : spots.map((s) => s.y).reduce((a, b) => a + b) / spots.length;

    final highestSpot = spots.isEmpty
        ? 0.0
        : spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final effectiveMaxY = maxY > highestSpot
        ? maxY
        : (highestSpot > 0 ? highestSpot : 1.0);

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
                const Icon(Icons.insights_rounded, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  'Daily Habits Completed',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  'Avg: ${avg.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: effectiveMaxY,
                  clipData: const FlClipData.all(),
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
                        final idx = s.x.toInt();
                        final label = (idx >= 0 && idx < labels.length)
                            ? labels[idx]
                            : '';
                        return LineTooltipItem(
                          '$label: ${s.y.toInt()}/${effectiveMaxY.toInt()} habits',
                          const TextStyle(color: Colors.white),
                        );
                      }).toList(),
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
                        reservedSize: 28,

                        interval: 1,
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
                          if (idx < 0 || idx >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              labels[idx],
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: Colors.teal,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.teal.withValues(alpha: 0.15),
                      ),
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

/// Shared month switcher controlling all individual habit cards below it
class _MonthSelectorHeader extends StatelessWidget {
  final DateTime selectedMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const _MonthSelectorHeader({
    required this.selectedMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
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

    return Row(
      children: [
        Text(
          'Habit Breakdown',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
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
    );
  }
}

/// Horizontal bar chart card for a single dynamic Habit (Week 1 - Week 4)
class _HabitHorizontalBarCard extends StatelessWidget {
  final Habit habit;
  final List<int> weeklyCounts;

  const _HabitHorizontalBarCard({
    required this.habit,
    required this.weeklyCounts,
  });

  @override
  Widget build(BuildContext context) {
    const weekLabels = ['Week 1', 'Week 2', 'Week 3', 'Week 4'];
    final totalDays = weeklyCounts.reduce((a, b) => a + b);

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Habit Icon + Name + Monthly Total
            Row(
              children: [
                Icon(habit.icon, color: habit.color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habit.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '$totalDays days',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: habit.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Horizontal Bars (Week 1 - Week 4)
            for (int w = 0; w < 4; w++) ...[
              Row(
                children: [
                  SizedBox(
                    width: 54,
                    child: Text(
                      weekLabels[w],
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: weeklyCounts[w].clamp(0, 7) / 7,
                        minHeight: 12,
                        backgroundColor: habit.color.withValues(alpha: 0.15),
                        color: habit.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${weeklyCounts[w].clamp(0, 7)}d',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (w < 3) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  final Habit habit;
  final int streak;

  const _HabitStreakCard({required this.habit, required this.streak});

  @override
  Widget build(BuildContext context) {
    final isHot = streak > 0;

    return Container(
      width: 138,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isHot
              ? [habit.color.withValues(alpha: 0.85), habit.color]
              : [Colors.grey.shade400, Colors.grey.shade500],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: (isHot ? habit.color : Colors.grey).withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle oversized background icon for a playful look
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              habit.icon,
              size: 68,
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Habit icon pill + Flame badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(habit.icon, color: Colors.white, size: 16),
                  ),
                  const Spacer(),
                  Text(
                    isHot ? '🔥' : '💤',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
              const Spacer(),

              // Big Streak Number + "days" label
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$streak',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    streak == 1 ? 'day' : 'days',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Habit Name
              Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
