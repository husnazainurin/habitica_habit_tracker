
import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

import '../services/storage_service.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() => _GoalAddEditScreen();
}

class _OpenHabitEditor extends StatelessWidget {
  final Habit? habit;

  const _OpenHabitEditor({this.habit});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        
      ],
    
    );
  }
}

class _GoalAddEditScreen extends State<GoalAddEditScreen> {
  final _storage = LocalStorage();
  List<Habit> _habits = [];

  @override
  void initState() {
    super.initState();
    _storage.load().then((items) {
      if (!mounted) return;
      setState(() => _habits = items);
    });
  }

  // NAVIGATION ---------------------------------------------

  void _openHabitEditor([Habit? habit]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _OpenHabitEditor(habit: habit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Your Habits'),
      ),

      // ADD BUTTON -----------------------------------------

      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openHabitEditor(),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Habit',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // BODY ------------------------------------------------

      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: _habits.isEmpty
            ? const Center(
                child: Text(
                  'No habits yet. Tap "Add Habit" below to create one.',
                  style: TextStyle(fontSize: 14),
                ),
              )
            : ListView.builder(
                itemCount: _habits.length,
                itemBuilder: (context, index) {
                  final habit = _habits[index];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            habit.color.withValues(alpha: 0.16),
                        child: Icon(
                          habit.icon,
                          color: habit.color,
                        ),
                      ),
                      title: Text(
                        habit.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(
                        habit.reminder?.isNotEmpty == true
                            ? habit.reminder!
                                .map((t) => t.format(context))
                                .join(', ')
                            : 'No reminder',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.black87,
                        ),
                        onPressed: () => _openHabitEditor(habit),
                        tooltip: 'Edit ${habit.name}',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
