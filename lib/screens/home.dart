import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
import 'package:intl/intl.dart';

import 'dart:typed_data';

import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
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
          const Icon(
            Icons.local_fire_department_sharp,
            color: Color.fromARGB(255, 255, 85, 0),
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
  final List<Habit> habits;

  const DetailPopup({super.key, required this.log, required this.habits});

  List<String> getCompletedHabitNames(DailyLog log, List<Habit> allHabits) {
    return allHabits
        .where((habit) => log.completedHabitID.contains(habit.id))
        .map((habit) => habit.name)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    List<String> completedHabits = getCompletedHabitNames(log, habits);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(DateFormat('EEEE, dd MMM').format(log.date)),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Status: ${log.achieved ? 'Target Achieved' : 'Target Not Achieved'}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: log.achieved ? Colors.green : Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'Completed Habits',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: completedHabits.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(
                      completedHabits[index],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                },
              ),
            ),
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

class HomeScreenState extends State<HomeScreen> {
  final _storage = LocalStorage();
  List<Habit> _habits = [];
  late List<DailyLog> _dailyLogs = [];
  Uint8List? _avatarBytes;

  @override
  void initState() {
    super.initState();
    refresh();
    _loadAvatarBytes();
  }

  Future<void> _loadAvatarBytes() async {
    try {
      final profile = await _storage.loadProfile();
      if (!mounted) return;
      setState(() {
        _avatarBytes = profile.profileImageBytes;
      });
    } catch (e) {
      debugPrint('Failed to load avatar in home: $e');
    }
  }

  Future<void> refresh() async {
    final habits = await _storage.loadHabit();
    final logs = await _storage.loadLog();
    if (!mounted) return;
    setState(() {
      _habits = habits;
      _dailyLogs = logs;
    });
  }

  Future<void> _updateHabitCount(int index, int delta) async {
    final habit = _habits[index];
    final newCount = (habit.count + delta).clamp(0, habit.quantity);

    final updatedHabit = Habit(
      id: habit.id,
      name: habit.name,
      icon: habit.icon,
      color: habit.color,
      quantity: habit.quantity,
      count: newCount,
      completed: newCount >= habit.quantity,
    );

    setState(() {
      _habits[index] = updatedHabit;
    });

    final allCompleted =
        _habits.isNotEmpty && _habits.every((h) => h.completed);

    if (allCompleted) {
      await _addOrUpdateTodayLog();
    } else {
      await _deleteLog(DateTime.now());
    }

    await _storage.saveHabit(_habits);
  }

  Future<void> _addOrUpdateTodayLog() async {
    final today = DateTime.now();
    final alreadyLogged = _dailyLogs.any(
      (log) => DateUtils.isSameDay(log.date, today),
    );

    if (alreadyLogged) return;

    final newLog = DailyLog(
      date: today,
      completedHabitID: _habits.map((h) => h.id).toList(),
      achieved: true,
    );

    setState(() {
      // Insert at index 0 so the newest log is first for streak counting and .take(7)
      _dailyLogs.insert(0, newLog);
    });

    await _storage.saveLog(_dailyLogs);
  }

  Future<void> _deleteLog(DateTime date) async {
    final hadLog = _dailyLogs.any((log) => DateUtils.isSameDay(log.date, date));
    if (!hadLog) return;

    setState(() {
      _dailyLogs.removeWhere((log) => DateUtils.isSameDay(log.date, date));
    });

    await _storage.saveLog(_dailyLogs);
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

    final int completedCounter = _habits.where((h) => h.completed).length;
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
                onTap: () async {
                  await Navigator.pushNamed(context, '/profile');
                  if (!mounted) return;
                  await _loadAvatarBytes(); // Re-reads saved profileImageBytes from LocalStorage
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundImage: _avatarBytes != null
                        ? MemoryImage(_avatarBytes!)
                        : null,
                    child: _avatarBytes == null
                        ? Icon(
                            Icons.person,
                            color: Theme.of(context).colorScheme.onPrimary,
                          )
                        : null,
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
                        child: _habits.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Text(
                                    'No habits added yet. Start adding habits in Add/Edit habit page.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.all(8),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 1.5,
                                    ),
                                itemCount: _habits.length,
                                itemBuilder: (context, index) {
                                  final habit = _habits[index];
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            CircleAvatar(
                                              radius: 16,
                                              backgroundColor: habit.color
                                                  .withValues(alpha: 0.16),
                                              child: Icon(
                                                habit.completed
                                                    ? Icons.check
                                                    : habit.icon,
                                                color: habit.color,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                habit.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              onPressed: () =>
                                                  _updateHabitCount(index, -1),
                                              icon: const Icon(Icons.remove),
                                            ),
                                            Text(
                                              '${habit.count} / ${habit.quantity}',
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  _updateHabitCount(index, 1),
                                              icon: const Icon(Icons.add),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          completedCounter == 0
                              ? ''
                              : (_habits.isNotEmpty &&
                                        completedCounter >= _habits.length
                                    ? 'Target Completed!'
                                    : '$completedCounter/${_habits.length} target achieved. Keep it up!'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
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
                        builder: (context) =>
                            DetailPopup(log: shown[index], habits: _habits),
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
                    tileColor: Theme.of(context).colorScheme.onSurface,
                    title: Text(
                      DateFormat('EEEE, dd MMM').format(shown[index].date),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    subtitle: Text(
                      'Daily progress',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16),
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
