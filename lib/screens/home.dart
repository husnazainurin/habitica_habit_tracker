import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:habitica_habit_tracker/models/habit.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:intl/intl.dart';

import '../services/storage_service.dart';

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
            color: const Color.fromARGB(255, 255, 85, 0),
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

class DetailPopup extends StatelessWidget {
  final DailyLog log;

  const DetailPopup({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(DateFormat('EEEE, dd MMM').format(log.date)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min, // Shrink-wraps height to content
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Placeholder content
            Text('Achieved: ${log.achieved}'),
            const SizedBox(height: 12),
            const Text('This is the detail screen.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _HomeScreen extends State<HomeScreen> {
  final _storage = LocalStorage();
  List<Habit> _habits = [];
  late List<DailyLog> _dailyLogs = [];

  @override
  void initState() {
    super.initState();

    _storage.load().then((items) => setState(() => _habits = items));
    _dailyLogs = List.of(sampleLogs);
  }

  @override
  Widget build(BuildContext context) {
    int streakCounter = 0;
    for (final log in _dailyLogs) {
      if (log.achieved) {
        streakCounter++;
      } else {
        break;
      }
    }

    final shown = _dailyLogs.take(7).toList();

    return Scaffold(
      appBar: PreferredSize(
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
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/profile'),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: CircleAvatar(
                    radius: 24,
                    child: Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Widget
              _StreakHero(streakCounter),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  height: 300,
                  padding: const EdgeInsets.only(top: 12),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Today Progress',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 1.5,
                              ),
                          itemCount: _habits.length,
                          itemBuilder: (context, index) {
                            return Container(
                              height: 30,
                              width: 50,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(_habits[index].icon, size: 32),
                                    const SizedBox(height: 4),
                                    Text(
                                      _habits[index].name,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'Target: ${_habits[index].quantity}',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'Count: ${_habits[index].count}',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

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
                padding: const EdgeInsets.all(8),
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => DetailPopup(log: shown[index]),
                      );
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      child: Text(DateFormat('E').format(shown[index].date)),
                    ),
                    tileColor: const Color.fromARGB(255, 255, 255, 255),
                    title: Text(
                      DateFormat('EEEE, dd MMM').format(shown[index].date),
                      style: TextStyle(
                      color: Colors.black,), // Built-in color
                    ),
                    subtitle: const Text('Daily progress',style: TextStyle(
                      color: Colors.black), ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
