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
  const _StreakHero();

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
            '3',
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

          const SizedBox(height: 12),
        ],
      ),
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
                Expanded(
                  child: Container(
                    height: 100,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Container(
                    height: 100,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 100,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Container(
                    height: 100,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(),
                  ),
                ),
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
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      // APP BAR ---------------------------------------------------------------------------------------------------------
      appBar: AppBar(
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
      // APP BAR ---------------------------------------------------------------------------------------------------------

      // BODY ------------------------------------------------------------------------------------------------------------
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Widget
              _StreakHero(),

              // Progress Summary Widget
              _ProgressCard(),

              // HISTORICAL DAILY LOGS ----------------------------------
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Daily Log',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _dailyLogs.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(
                      DateFormat('EEEE, dd MMM').format(_dailyLogs[index].date),
                    ),
                    subtitle: const Text('Daily progress'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  );
                },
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
