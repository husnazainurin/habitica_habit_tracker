
import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/goals.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() =>
      _GoalAddEditScreenState();
}

class _GoalAddEditScreenState
    extends State<GoalAddEditScreen> {

  late double sleepTarget;
  late int waterTarget;

  late List<int> workoutDays;
  late List<int> cutSugarDays;

  // Monday = 0, Sunday = 6
  final List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();

    // Get the initial values from sampleGoal.
    sleepTarget = sampleGoal.sleepTarget;
    waterTarget = sampleGoal.waterTarget;

    workoutDays = List<int>.from(sampleGoal.exerciseDay);
    cutSugarDays = List<int>.from(sampleGoal.cheatDay);

    workoutDays.sort();
    cutSugarDays.sort();
  }

  // Display a message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Confirm before deleting an individual day.
  Future<bool?> _confirmDelete(String day) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Day'),
        content: Text(
          'Are you sure you want to remove $day?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // Edit sleeping or water target.
  Future<void> _editTarget({
    required String habitName,
    required String currentValue,
    required String unit,
    required bool isInteger,
  }) async {

    final controller = TextEditingController(
      text: currentValue,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $habitName'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(
            decimal: !isInteger,
          ),
          decoration: InputDecoration(
            labelText: 'Daily Goal',
            suffixText: unit,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = controller.text.trim();

              final valid = isInteger
                  ? (int.tryParse(value) ?? 0) > 0
                  : (double.tryParse(value) ?? 0) > 0;

              if (!valid) {
                return;
              }

              Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result == null || !mounted) return;

    setState(() {
      if (habitName == 'Sleeping') {
        sleepTarget = double.parse(result);
      } else if (habitName == 'Water') {
        waterTarget = int.parse(result);
      }
    });

    _showMessage('$habitName goal updated');
  }

  // Edit workout or cut-sugar days.
  Future<void> _editDays({
    required String habitName,
    required List<int> currentDays,
  }) async {

    List<int> selectedDays = List<int>.from(currentDays);

    final result = await showDialog<List<int>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {

            return AlertDialog(
              title: Text('Edit $habitName Days'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: List.generate(7, (index) {

                    return CheckboxListTile(
                      title: Text(weekdays[index]),
                      value: selectedDays.contains(index),
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) {
                            selectedDays.add(index);
                          } else {
                            selectedDays.remove(index);
                          }

                          selectedDays.sort();
                        });
                      },
                    );
                  }),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      context,
                      selectedDays,
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      if (habitName == 'Workout') {
        workoutDays = result;
      } else {
        cutSugarDays = result;
      }
    });

    _showMessage('$habitName days updated');
  }

  // Display one individual day.
  // Only this widget can be swiped to delete.
  Widget _buildDayTile({
    required int dayIndex,
    required String habitName,
    required List<int> dayList,
  }) {

    final dayName = weekdays[dayIndex];
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey('$habitName-$dayIndex'),

      direction: DismissDirection.endToStart,

      confirmDismiss: (direction) async {
        return await _confirmDelete(dayName);
      },

      onDismissed: (direction) {
        setState(() {
          dayList.remove(dayIndex);
        });

        _showMessage('$dayName removed from $habitName');
      },

      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.delete,
          color: colors.onError,
        ),
      ),

      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          dense: true,
          leading: Icon(
            Icons.calendar_today,
            color: colors.onSurface,
          ),
          title: Text(dayName),
        ),
      ),
    );
  }

  // Display the list of fixed days.
  Widget _buildDaysList({
    required String habitName,
    required List<int> days,
  }) {

    if (days.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'No days selected. Tap edit to add days.',
          style: TextStyle(fontSize: 13),
        ),
      );
    }

    return Column(
      children: days.map((day) {
        return _buildDayTile(
          dayIndex: day,
          habitName: habitName,
          dayList: days,
        );
      }).toList(),
    );
  }

  // Reusable habit card.
  Widget _buildHabitCard({
    required String name,
    required IconData icon,
    required String goal,
    required VoidCallback onEdit,
    List<int>? days,
  }) {

    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [

                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(
                    icon,
                    color: colors.onSecondaryContainer,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        goal,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // Edit button.
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: colors.onSurface,
                  ),
                  onPressed: onEdit,
                  tooltip: 'Edit $name',
                ),
              ],
            ),

            // Display fixed days if this habit has them.
            if (days != null) ...[
              const Divider(height: 20),

              Text(
                'Fixed Days',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 6),

              _buildDaysList(
                habitName: name,
                days: days,
              ),
            ],
          ],
        ),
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

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Swipe left on a selected day to remove it.',
              style: TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                children: [

                  // 1. Sleeping
                  _buildHabitCard(
                    name: 'Sleeping',
                    icon: Icons.bedtime,
                    goal: '$sleepTarget hours',
                    onEdit: () {
                      _editTarget(
                        habitName: 'Sleeping',
                        currentValue: sleepTarget.toString(),
                        unit: 'hours',
                        isInteger: false,
                      );
                    },
                  ),

                  // 2. Water
                  _buildHabitCard(
                    name: 'Water',
                    icon: Icons.water_drop,
                    goal: '$waterTarget glasses',
                    onEdit: () {
                      _editTarget(
                        habitName: 'Water',
                        currentValue: waterTarget.toString(),
                        unit: 'glasses',
                        isInteger: true,
                      );
                    },
                  ),

                  // 3. Workout
                  _buildHabitCard(
                    name: 'Workout',
                    icon: Icons.fitness_center,
                    goal: '${workoutDays.length} selected days',
                    days: workoutDays,
                    onEdit: () {
                      _editDays(
                        habitName: 'Workout',
                        currentDays: workoutDays,
                      );
                    },
                  ),

                  // 4. Cut Sugar
                  _buildHabitCard(
                    name: 'Cut Sugar',
                    icon: Icons.cake,
                    goal: '${cutSugarDays.length} selected days',
                    days: cutSugarDays,
                    onEdit: () {
                      _editDays(
                        habitName: 'Cut Sugar',
                        currentDays: cutSugarDays,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
