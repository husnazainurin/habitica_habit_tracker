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
    _loadHabits();
  }

  // Loads saved habits from local storage
  Future<void> _loadHabits() async {
    final items = await _storage.loadHabit();
    if (!mounted) return;
    setState(() => _habits = List<Habit>.from(items));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Confirms before deleting a habit
  Future<bool?> _confirmDelete(String habitName) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "$habitName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Opens AddHabitScreen for adding (index == null) or editing (index != null)
  Future<void> _openHabitEditor([int? index]) async {
    final isEditing = index != null;
    final result = await Navigator.of(context).push<Habit>(
      MaterialPageRoute(
        builder: (_) =>
            AddHabitScreen(initialHabit: isEditing ? _habits[index] : null),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (isEditing) {
        _habits[index] = result;
      } else {
        _habits.add(result);
      }
    });

    await _storage.saveHabit(_habits);
    _showMessage('"${result.name}" ${isEditing ? 'updated' : 'added'}');
  }

  // Deletes habit at index and saves to storage
  Future<void> _deleteHabit(int index) async {
    final removedName = _habits[index].name;
    setState(() {
      _habits.removeAt(index);
    });
    await _storage.saveHabit(_habits);
    _showMessage('"$removedName" deleted');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Manage Your Habits',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(letterSpacing: -0.3),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openHabitEditor(),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Habit',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: _habits.isEmpty
            ? Center(
                child: Text(
                  'No habits yet. Tap "Add Habit" below to create one.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              )
            : ListView.builder(
                itemCount: _habits.length,
                itemBuilder: (context, index) {
                  final habit = _habits[index];

                  return Dismissible(
                    key: ValueKey('${habit.name}-$index'),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmDelete(habit.name),
                    onDismissed: (_) => _deleteHabit(index),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.delete, color: colors.onError),
                    ),
                    child: Card(
                      color: Theme.of(context).colorScheme.primary,
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: habit.color.withValues(alpha: 0.5),
                          child: Icon(habit.icon, color: habit.color),
                        ),
                        title: Text(
                          habit.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        subtitle: Text(
                          habit.reminder?.isNotEmpty == true
                              ? habit.reminder!
                                    .map((t) => t.format(context))
                                    .join(', ')
                              : 'No reminder',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                          onPressed: () => _openHabitEditor(index),
                          tooltip: 'Edit ${habit.name}',
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
