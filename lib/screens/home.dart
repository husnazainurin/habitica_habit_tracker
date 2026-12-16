import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/goals.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:habitica_habit_tracker/models/goal.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _StreakHero extends StatelessWidget {
  final int streakCount;
  const _StreakHero(this.streakCount);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.local_fire_department_sharp,
            color: Theme.of(context).colorScheme.onSurface,
            size: 52,
          ),
          Text(
            '$streakCount',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 40,
            ),
          ),
          Text(
            'Current Streak',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              streakCount == 0
                  ? 'Start accomplishing now to create your momentum!'
                  : 'Keep it up!',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatefulWidget {
  final Goal goal;
  final DailyLog log;
  final Function(DailyLog) onUpdate;

  const _ProgressCard({
    required this.goal,
    required this.log,
    required this.onUpdate,
  });

  @override
  State<_ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<_ProgressCard> {
  DateTime? _sleepStartTime;
  DateTime? _exerciseStartTime;

  void _toggleSleepSession() {
    if (_sleepStartTime == null) {
      setState(() {
        _sleepStartTime = DateTime.now();
      });
    } else {
      final duration = DateTime.now().difference(_sleepStartTime!);
      final additionalHours = duration.inSeconds / 3600.0;
      _updateLog(sleepHours: widget.log.sleepHours + additionalHours);
      setState(() {
        _sleepStartTime = null;
      });
    }
  }

  void _toggleExerciseSession() {
    if (_exerciseStartTime == null) {
      setState(() {
        _exerciseStartTime = DateTime.now();
      });
    } else {
      final duration = DateTime.now().difference(_exerciseStartTime!);
      if (duration.inSeconds > 0) {
        _updateLog(didExercise: true);
      }
      setState(() {
        _exerciseStartTime = null;
      });
    }
  }

  void _updateLog({
    int? waterGlasses,
    double? sleepHours,
    bool? isNoSugar,
    bool? didExercise,
  }) {
    final updatedLog = DailyLog(
      date: widget.log.date,
      waterGlasses: waterGlasses ?? widget.log.waterGlasses,
      sleepHours: sleepHours ?? widget.log.sleepHours,
      isNoSugar: isNoSugar ?? widget.log.isNoSugar,
      didExercise: didExercise ?? widget.log.didExercise,
      achieve: widget.log.achieve,
    );

    widget.onUpdate(updatedLog);
  }

  Widget _buildGoalCard(BuildContext context, String title, Widget content) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(title), content],
      ),
    );
  }

  Widget _waterCard(BuildContext context) {
    return _buildGoalCard(
      context,
      'Water',
      Column(
        children: [
          Text(
            '${widget.log.waterGlasses} / ${widget.goal.waterTarget}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text('Glasses'),
          ElevatedButton(
            onPressed: () =>
                _updateLog(waterGlasses: widget.log.waterGlasses + 1),
            child: Text('I drank a glass!'),
          ),
        ],
      ),
    );
  }

  Widget _sleepCard(BuildContext context) {
    final isSleeping = _sleepStartTime != null;
    return _buildGoalCard(
      context,
      'Sleep',
      Column(
        children: [
          Text(
            '${widget.log.sleepHours.toStringAsFixed(1)} / ${widget.goal.sleepTarget}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text('Hours'),
          ElevatedButton(
            onPressed: _toggleSleepSession,
            child: Text(
              isSleeping ? 'Stop Sleep Session' : 'Start Sleep Session',
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseCard(BuildContext context) {
    final isExercising = _exerciseStartTime != null;
    return _buildGoalCard(
      context,
      'Exercise',
      Column(
        children: [
          Icon(
            widget.log.didExercise ? Icons.check_circle : Icons.fitness_center,
            size: 28,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _toggleExerciseSession,
              child: Text(
                isExercising
                    ? 'Stop Exercise Session'
                    : 'Start Exercise Session',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sugarCard(BuildContext context) {
    return _buildGoalCard(
      context,
      'Sugar',
      Column(
        children: [
          Icon(
            widget.log.isNoSugar ? Icons.check_circle : Icons.cake,
            size: 28,
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () => _updateLog(isNoSugar: false), child: Text('I ate some sugar.'))
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PROGRESS BAR ------------------------
            Text(
              'Today\'s progress',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // PROGRESS CARDS ---------------------
            // WATER & SLEEP
            Row(
              children: [
                Expanded(child: _waterCard(context)),
                const SizedBox(width: 12),
                Expanded(child: _sleepCard(context)),
              ],
            ),

            const SizedBox(height: 12),

            // EXERCISE & SUGAR
            Row(
              children: [
                Expanded(child: _exerciseCard(context)),
                const SizedBox(width: 12),
                Expanded(child: _sugarCard(context)),
              ],
            ),

            // PROGRESS CARDS --------------------------------
          ],
        ),
      ),
    );
  }
}

class _HomeScreen extends State<HomeScreen> {
  late List<DailyLog> _dailyLogs;
  late Goal _goal;

  // Initialize today's log directly with a default value.
  // This prevents LateInitializationError if build accesses it.
  late DailyLog _todayLog = _createTodayLog();

  // Create today's log
  DailyLog _createTodayLog() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Get today's log if it already exists in sample data.
    // Otherwise, create a new empty log.
    return _dailyLogs.firstWhere(
      (log) =>
          log.date.year == today.year &&
          log.date.month == today.month &&
          log.date.day == today.day,
      orElse: () => DailyLog(
        date: today,
        waterGlasses: 0,
        sleepHours: 0.0,
        isNoSugar: true,
        didExercise: false,
        achieve: false,
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    _dailyLogs = List.of(sampleDailyLogs);
    _goal = sampleGoal;

    // Initialize today's log after loading sample data.
    _todayLog = _createTodayLog();
  }

  // Update today's daily log
  void _updateTodayLog(DailyLog updatedLog) {
    setState(() {
      _todayLog = updatedLog;
    });
  }

  @override
  Widget build(BuildContext context) {
    int streakCounter = 0;

    for (final log in _dailyLogs) {
      if (log.achieve) {
        streakCounter++;
      } else {
        break;
      }
    }

    // Exclude today's log from historical daily logs
    final shown = _dailyLogs
        .where(
          (log) =>
              log.date.year != _todayLog.date.year ||
              log.date.month != _todayLog.date.month ||
              log.date.day != _todayLog.date.day,
        )
        .take(7)
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,

      appBar: PreferredSize(
        // Add your desired top margin (e.g., 20) to the standard toolbar height
        preferredSize: const Size.fromHeight(kToolbarHeight + 20),
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
          child: AppBar(
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            title: Text(
              'Habitica',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: CircleAvatar(
                  radius: 24,
                  backgroundImage: AssetImage('assets/profile_pic.jpg'),
                ),
              ),
            ],
          ),
        ),
      ),
      // APP BAR ---------------------------------------------------------------------------------------------------------

      // APP BAR ---------------------------------------------------------------------------------------------------------

      // BODY ------------------------------------------------------------------------------------------------------------
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Widget
              _StreakHero(streakCounter),

              // Progress Summary Widget
              _ProgressCard(
                goal: _goal,
                log: _todayLog,
                onUpdate: _updateTodayLog,
              ),

              // HISTORICAL DAILY LOGS ----------------------------------
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Logs',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/detail');
                      },
                      child: const Text(
                        'View Dashboard',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),

              ListView.separated(
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      child: Text(DateFormat('E').format(shown[index].date)),
                    ),
                    tileColor: Colors.white,
                    title: Text(
                      DateFormat('EEEE, dd MMM').format(shown[index].date),
                    ),
                    subtitle: const Text('Daily progress'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  );
                },
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'View More',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ),

              // HISTORICAL DAILY LOGS ----------------------------------
            ],
          ),
        ),
      ),
      // BODY ------------------------------------------------------------------------------------------------------------
    );
  }
}
