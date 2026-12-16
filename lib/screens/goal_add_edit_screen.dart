import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';
import 'package:habitica_habit_tracker/screens/add_habit.dart';

import '../services/storage_service.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() => _GoalAddEditScreenState();
}

class _GoalAddEditScreenState extends State<GoalAddEditScreen> {
  final _storage = LocalStorage();

  List<Habit> _habits = [];

  @override
  void initState() {
    super.initState();

    _storage.load().then((items) => setState(() => _habits = items));
  }

  // ADD HABIT
  Future<void> _addHabit() async {
    final habit = await showDialog<Habit>(
      context: context,
      builder: (context) => const AddHabitDialog(),
    );

    if (habit == null) return;

    setState(() {
      _habits.add(habit);
    });
    await _storage.save(_habits);
  }

  // DELETE HABIT
  Future<void> _deleteHabit(int index) async {
    setState(() {
      _habits.removeAt(index);
    });
    await _storage.save(_habits); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Goal'),
        actions: [
          IconButton(
            onPressed: _addHabit,
            icon: const Icon(Icons.add_circle_outline),
            iconSize: 28,
          ),
        ],
      ),

      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('This is the edit screen for goal'),
          ),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: _habits.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final habit = _habits[index];

                return ListTile(
                  leading: Icon(habit.icon, color: habit.color),
                  title: Text(habit.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteHabit(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
