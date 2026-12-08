
import 'package:flutter/material.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() => _GoalAddEditScreenState();
}

class _GoalAddEditScreenState extends State<GoalAddEditScreen> {
  final List<Map<String, dynamic>> habits = [
    {
      'name': 'Sleeping',
      'goal': '8 hours',
      'icon': Icons.bedtime,
    },
    {
      'name': 'Water',
      'goal': '2500 ml',
      'icon': Icons.water_drop,
    },
    {
      'name': 'Workout',
      'goal': '1 hour',
      'icon': Icons.fitness_center,
    },
    {
      'name': 'Cut sugar',
      'goal': 'Reduce sugar intake',
      'icon': Icons.cake,
    },
  ];

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deleteHabit(int index) async {
  final habitName = habits[index]['name'] as String;

  final confirmed = await confirmDelete(habitName);

  if (confirmed == true && mounted) {
    setState(() {
      habits.removeAt(index);
    });

    _showMessage('Deleted "$habitName"');
  }
}

  // EDIT HABIT GOAL
  void editGoal(int index) {
    final controller = TextEditingController(
      text: habits[index]['goal'] as String,
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Edit ${habits[index]['name']}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Goal',
              hintText: 'Enter your new goal',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final updated = controller.text.trim();

                if (updated.isNotEmpty) {
                  setState(() {
                    habits[index]['goal'] = updated;
                  });

                  Navigator.pop(dialogContext);
                  _showMessage(
                    'Updated ${habits[index]['name']} goal',
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).whenComplete(() => controller.dispose());
  }

  // ADD NEW HABIT
  void addHabit() {
    final nameController = TextEditingController();
    final goalController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Read',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: goalController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Habit goal',
                  hintText: 'e.g. 20 pages',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final goal = goalController.text.trim();

                if (name.isNotEmpty && goal.isNotEmpty) {
                  setState(() {
                    habits.add({
                      'name': name,
                      'goal': goal,
                      'icon': Icons.star,
                    });
                  });

                  Navigator.pop(dialogContext);
                  _showMessage('Added "$name"');
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      goalController.dispose();
    });
  }

  // CONFIRM DELETE
  Future<bool?> confirmDelete(String habitName) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Habit?'),
          content: Text('Remove "$habitName" from your habits?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Your Habits'),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(35),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 10,
            ),
            child: Row(
              children: [
                const SizedBox(width: 6),
                Text(
                  'Swipe left or tap the delete icon to remove a habit.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: habits.isEmpty
          ? const Center(
              child: Text(
                'No habits yet. Tap + to add one.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];

                final String habitName =
                    habit['name'] as String;
                final String habitGoal =
                    habit['goal'] as String;
                final IconData habitIcon =
                    habit['icon'] as IconData;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('${habitName}_$index'),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) =>
                        confirmDelete(habitName),
                    onDismissed: (_) {
                      setState(() {
                        habits.removeAt(index);
                      });

                      _showMessage('Deleted "$habitName"');
                    },
                    background: Container(
                      decoration: BoxDecoration(
                        color: Colors.red.shade600,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                    ),
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          child: Icon(
                            habitIcon,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                        ),
                        title: Text(
                          habitName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(habitGoal),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit button
                            IconButton(
                              tooltip: 'Edit goal',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => editGoal(index),
                            ),

                            // Delete button
                            IconButton(
                              tooltip: 'Delete habit',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _deleteHabit(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: addHabit,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        tooltip: 'Add habit',
        child: const Icon(Icons.add),
      ),
    );
  }
}
