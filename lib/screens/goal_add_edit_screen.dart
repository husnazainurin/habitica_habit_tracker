import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/habits.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() => _GoalAddEditScreenState();
}

class _GoalAddEditScreenState extends State<GoalAddEditScreen> {

  // HABIT VARIABLES ---------------------------------------------

  late List<Habit> habits;

  // INITIALISE HABITS ------------------------------------------

  @override
  void initState() {
    super.initState();

    habits = sampleHabits
        .map(
          (habit) => Habit(
            name: habit.name,
            icon: habit.icon,
            color: habit.color,
            reminder: habit.reminder != null
                ? List<TimeOfDay>.from(habit.reminder!)
                : null,
            completed: habit.completed,
          ),
        )
        .toList();
  }

  // SHOW MESSAGE -----------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // DELETE CONFIRMATION DIALOG ---------------------------------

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

  // REMOVE HABIT -----------------------------------------------

  Future<void> _deleteHabit(int index) async {
    if (index < 0 || index >= habits.length) return;

    final habitName = habits[index].name;
    final confirmed = await _confirmDelete(habitName);

    if (confirmed != true || !mounted) return;

    setState(() {
      habits.removeAt(index);
    });

    _showMessage('"$habitName" deleted');
  }

  // OPEN NEW HABIT PAGE ----------------------------------------

  Future<void> _openAddHabitPage() async {
    final newHabit = await Navigator.of(context).push<Habit>(
      MaterialPageRoute(
        builder: (context) => const _NewHabitScreen(),
      ),
    );

    if (newHabit == null || !mounted) return;

    setState(() {
      habits.add(newHabit);
    });

    _showMessage('"${newHabit.name}" added');
  }

  // FORMAT REMINDER TEXT ---------------------------------------

  String _formatReminders(BuildContext context, List<TimeOfDay>? reminders) {
    if (reminders == null || reminders.isEmpty) {
      return 'No reminder';
    }
    return reminders.map((t) => t.format(context)).join(', ');
  }

  // BUILD MAIN SCREEN ------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // APP BAR ------------------------------------------------

      appBar: AppBar(
        title: const Text('Manage Your Habits'),
      ),

      // ADD BUTTON ---------------------------------------------

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabitPage,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),

      // BODY ---------------------------------------------------

      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        child: habits.isEmpty
            ? const Center(
                child: Text(
                  'No habits yet. Tap "Add Habit" below to create one.',
                  style: TextStyle(fontSize: 14),
                ),
              )
            : ListView.builder(
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  final colors = Theme.of(context).colorScheme;

                  return Dismissible(
                    key: ValueKey('${habit.name}-$index'),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmDelete(habit.name),
                    onDismissed: (_) {
                      setState(() {
                        habits.removeAt(index);
                      });
                      _showMessage('"${habit.name}" deleted');
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.delete,
                        color: colors.onError,
                      ),
                    ),
                    child: _HabitCard(
                      habit: habit,
                      reminderText: _formatReminders(context, habit.reminder),
                      onToggleCompleted: (value) {
                        setState(() {
                          habit.completed = value;
                        });
                      },
                      onDelete: () => _deleteHabit(index),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

// HABIT CARD WIDGET --------------------------------------------

class _HabitCard extends StatelessWidget {
  final Habit habit;
  final String reminderText;
  final ValueChanged<bool> onToggleCompleted;
  final VoidCallback onDelete;

  const _HabitCard({
    required this.habit,
    required this.reminderText,
    required this.onToggleCompleted,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // HABIT ICON ---------------------------------------

            CircleAvatar(
              backgroundColor: habit.color.withValues(alpha: 0.16),
              child: Icon(
                habit.icon,
                color: habit.color,
              ),
            ),

            const SizedBox(width: 12),

            // HABIT DETAILS ------------------------------------

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reminderText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // BOOLEAN COMPLETION TOGGLE ------------------------

            Checkbox(
              value: habit.completed,
              onChanged: (val) {
                if (val != null) {
                  onToggleCompleted(val);
                }
              },
            ),

            // DELETE BIN ICON ----------------------------------

            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              onPressed: onDelete,
              tooltip: 'Delete ${habit.name}',
            ),
          ],
        ),
      ),
    );
  }
}

// NEW HABIT SCREEN ---------------------------------------------

class _NewHabitScreen extends StatefulWidget {
  const _NewHabitScreen();

  @override
  State<_NewHabitScreen> createState() => _NewHabitScreenState();
}

class _NewHabitScreenState extends State<_NewHabitScreen> {
  // FORM & SELECTION VARIABLES ---------------------------------

  final TextEditingController _nameController = TextEditingController();

  final List<IconData> _icons = const [
    Icons.eco_rounded,
    Icons.local_cafe_rounded,
    Icons.bed_rounded,
    Icons.fitness_center_rounded,
    Icons.nightlight_round,
    Icons.menu_book_rounded,
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.palette_rounded,
    Icons.directions_run_rounded,
  ];

  final List<({String label, Color color})> _categories = const [
    (label: 'HEALTH', color: Colors.green),
    (label: 'MIND', color: Colors.deepPurple),
    (label: 'FOCUS', color: Colors.blue),
    (label: 'BODY', color: Colors.orange),
  ];

  int _selectedIconIndex = 0;
  int _selectedCategoryIndex = 0;
  TimeOfDay? _selectedReminder;

  // CLEANUP ----------------------------------------------------

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // PICK REMINDER TIME -----------------------------------------

  Future<void> _pickReminderTime() async {
    final initial = _selectedReminder ?? const TimeOfDay(hour: 8, minute: 30);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedReminder = picked;
    });
  }

  // CREATE HABIT -----------------------------------------------

  void _createHabit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final habit = Habit(
      name: name,
      icon: _icons[_selectedIconIndex],
      color: _categories[_selectedCategoryIndex].color,
      reminder: _selectedReminder != null ? [_selectedReminder!] : null,
      completed: false,
    );

    Navigator.of(context).pop(habit);
  }

  // BUILD NEW HABIT UI -----------------------------------------

  @override
  Widget build(BuildContext context) {
    final reminderLabel = _selectedReminder != null
        ? _selectedReminder!.format(context)
        : 'None';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F0),

      // TOP BAR ------------------------------------------------

      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F5F0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          'New Habit',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _createHabit,
            child: const Text(
              'CREATE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),

      // BODY ---------------------------------------------------

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. HABIT NAME --------------------------------------

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HABIT NAME',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Morning Yoga',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. ICON PICKER -------------------------------------

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ICON',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _icons.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final selected = index == _selectedIconIndex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _selectedIconIndex = index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? _categories[_selectedCategoryIndex]
                                  .color
                                  .withValues(alpha: 0.25)
                              : const Color(0xFFF6F5F0),
                          borderRadius: BorderRadius.circular(10),
                          border: selected
                              ? Border.all(
                                  color: Colors.black87,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: Icon(
                          _icons[index],
                          color: selected ? Colors.black87 : Colors.black54,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. CATEGORY / COLOR --------------------------------

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CATEGORY',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(_categories.length, (index) {
                    final cat = _categories[index];
                    final selected = index == _selectedCategoryIndex;

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index == _categories.length - 1 ? 0 : 10,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            setState(() {
                              _selectedCategoryIndex = index;
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                height: 54,
                                decoration: BoxDecoration(
                                  color: cat.color.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(10),
                                  border: selected
                                      ? Border.all(
                                          color: Colors.black87,
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. REMINDER ----------------------------------------

          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _pickReminderTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REMINDER',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reminderLabel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (_selectedReminder != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              _selectedReminder = null;
                            });
                          },
                          tooltip: 'Clear reminder',
                        ),
                      Icon(
                        Icons.notifications,
                        color: _categories[_selectedCategoryIndex].color,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}