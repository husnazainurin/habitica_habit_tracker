import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/goals.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:habitica_habit_tracker/models/goal.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:intl/intl.dart';

class DailyChecklistScreen extends StatefulWidget {
  const DailyChecklistScreen({super.key});

  @override
  State<DailyChecklistScreen> createState() => _DailyChecklistScreen();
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
            padding: EdgeInsets.all(16),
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

class _ProgressChildCard extends StatelessWidget {
  final String element;
  const _ProgressChildCard({super.key, this.element = 'null'});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(element),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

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
            Row(
              children: [
                Expanded(child: const _ProgressChildCard(element: 'Water')),

                const SizedBox(width: 12),

                Expanded(child: const _ProgressChildCard(element: 'Sleep')),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: const _ProgressChildCard(element: 'Exercise')),

                const SizedBox(width: 12),

                Expanded(child: const _ProgressChildCard(element: 'Sugar')),
              ],
            ),

            // PROGRESS CARDS --------------------------------
          ],
        ),
      ),
    );
  }
}

class _DailyChecklistScreen extends State<DailyChecklistScreen> {
  late List<DailyLog> _dailyLogs;
  late Goal _goal;

  @override
  void initState() {
    super.initState();

    _dailyLogs = List.of(sampleDailyLogs);
    _goal = sampleGoal;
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

    final shown = _dailyLogs.take(7).toList();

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
                padding: EdgeInsets.all(10),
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
              _ProgressCard(),

              // HISTORICAL DAILY LOGS ----------------------------------
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Logs',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    TextButton(
                      onPressed:(){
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
                padding: EdgeInsets.all(16),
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
