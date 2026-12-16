import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/data/daily_logs.dart';
import 'package:habitica_habit_tracker/data/habits.dart';
import 'package:habitica_habit_tracker/models/daily_log.dart';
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

    final latestHistory = sampleLogs.isNotEmpty
        ? sampleLogs.first.habitHistory
        : const <bool>[];

    habits = List.generate(sampleHabits.length, (index) {
      final source = sampleHabits[index];
      final isDone = index < latestHistory.length
          ? latestHistory[index]
          : source.completed;

      return Habit(
        name: source.name,
        icon: source.icon,
        color: source.color,
        reminder: source.reminder != null
            ? List<TimeOfDay>.from(source.reminder!)
            : null,
        completed: isDone,
      );
    });
  }

  // SYNC SAMPLE LOGS -------------------------------------------

  // SYNC SAMPLE LOGS -------------------------------------------

  void _syncLogsOnAddHabit() {
    for (final log in sampleLogs) {
      log.habitHistory.add(false);
    }
  }

  void _syncLogsOnDeleteHabit(int index) {
    for (final log in sampleLogs) {
      if (index >= 0 && index < log.habitHistory.length) {
        log.habitHistory.removeAt(index);
      }
    }
  }

  // SHOW MESSAGE -----------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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

  // OPEN ADD HABIT PAGE ----------------------------------------

  Future<void> _openHabitEditor([int? index]) async {
    final isEditing = index != null;
    final result = await Navigator.of(context).push<Habit>(
      MaterialPageRoute(
        builder: (_) =>
            _HabitEditorScreen(initialHabit: isEditing ? habits[index] : null),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (isEditing) {
        habits[index] = result;
      } else {
        habits.add(result);
        _syncLogsOnAddHabit();
      }
    });

    _showMessage('"${result.name}" ${isEditing ? 'updated' : 'added'}');
  }

  // BUILD MAIN SCREEN ------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      // APP BAR ------------------------------------------------

      appBar: AppBar(title: const Text('Manage Your Habits')),

      // ADD BUTTON ---------------------------------------------
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openHabitEditor,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Habit',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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

                  return Dismissible(
                    key: ValueKey('${habit.name}-$index'),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmDelete(habit.name),
                    onDismissed: (_) {
                      setState(() {
                        habits.removeAt(index);
                        _syncLogsOnDeleteHabit(index);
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
                      child: Icon(Icons.delete, color: colors.onError),
                    ),
                    child: Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: habit.color.withValues(alpha: 0.16),
                          child: Icon(habit.icon, color: habit.color),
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


// ADD / EDIT HABIT SCREEN --------------------------------------

class _HabitEditorScreen extends StatefulWidget {
  final Habit? initialHabit;

  const _HabitEditorScreen({this.initialHabit});

  @override
  State<_HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends State<_HabitEditorScreen> {
  // FORM & SELECTION VARIABLES ---------------------------------

  late final TextEditingController _nameController;

  final List<IconData> _icons = const [
    Icons.water_drop_rounded,
    Icons.bed_rounded,
    Icons.fitness_center_rounded,
    Icons.no_food_rounded,
    Icons.eco_rounded,
    Icons.local_cafe_rounded,
    Icons.nightlight_round,
    Icons.menu_book_rounded,
    Icons.star_rounded,
    Icons.directions_run_rounded,
  ];

  static const _colorOptions = <String, Color>{
    'MAROON': Color(0xFF561C24),
    'BLUE': Colors.blue,
    'PURPLE': Colors.deepPurple,
    'ORANGE': Colors.orange,
    'GREEN': Colors.green,
    'TEAL': Colors.teal,
    'INDIGO': Colors.indigo,
    'PINK': Colors.pink,
    'AMBER': Colors.amber,
    'SLATE': Colors.blueGrey,
  };

  late int _selectedIconIndex;
  late Color _selectedColor;
  TimeOfDay? _selectedReminder;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialHabit;
    _nameController = TextEditingController(text: initial?.name ?? '');
    final iconIdx = initial != null ? _icons.indexOf(initial.icon) : 0;
    _selectedIconIndex = iconIdx >= 0 ? iconIdx : 0;
    _selectedColor = _colorOptions.values.firstWhere(
      (c) => c.toARGB32() == initial?.color.toARGB32(),
      orElse: () => _colorOptions.values.first,
    );
    _selectedReminder = initial?.reminder?.firstOrNull;
  }

  // CLEANUP ----------------------------------------------------

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // PICK REMINDER TIME -----------------------------------------

  Future<void> _pickReminderTime() async {
    final initial = _selectedReminder ?? const TimeOfDay(hour: 8, minute: 30);
    final picked = await showTimePicker(context: context, initialTime: initial);

    if (picked == null || !mounted) return;

    setState(() {
      _selectedReminder = picked;
    });
  }

  // SAVE HABIT -------------------------------------------------

  void _saveHabit() {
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
      color: _selectedColor,
      reminder: _selectedReminder != null ? [_selectedReminder!] : null,
      completed: widget.initialHabit?.completed ?? false,
    );

    Navigator.of(context).pop(habit);
  }

  // BUILD NEW / EDIT HABIT UI ----------------------------------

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
        title: Text(
          _isEditing ? 'Edit Habit' : 'New Habit',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveHabit,
            child: Text(
              _isEditing ? 'SAVE' : 'CREATE',
              style: const TextStyle(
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
          _EditorSectionCard(
            title: 'HABIT NAME',
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g. Drink Water',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 18, color: Colors.black87),
            ),
          ),
          const SizedBox(height: 16),

          // 2. ICON PICKER
          _EditorSectionCard(
            title: 'ICON',
            child: GridView.builder(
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
                  onTap: () => setState(() => _selectedIconIndex = index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected
                          ? _selectedColor.withValues(alpha: 0.22)
                          : const Color(0xFFF6F5F0),
                      borderRadius: BorderRadius.circular(10),
                      border: selected
                          ? Border.all(color: Colors.black87, width: 2)
                          : null,
                    ),
                    child: Icon(
                      _icons[index],
                      color: selected ? _selectedColor : Colors.black54,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 3. COLOR PICKER
          _EditorSectionCard(
            title: 'COLOR',
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _colorOptions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, index) {
                final entry = _colorOptions.entries.elementAt(index);
                final selected =
                    entry.value.toARGB32() == _selectedColor.toARGB32();

                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _selectedColor = entry.value),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 40,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: entry.value,
                          borderRadius: BorderRadius.circular(10),
                          border: selected
                              ? Border.all(color: Colors.black87, width: 2.5)
                              : null,
                        ),
                        child: selected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 4. REMINDER
          _EditorSectionCard(
            title: 'REMINDER',
            onTap: _pickReminderTime,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    reminderLabel,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (_selectedReminder != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () => setState(() => _selectedReminder = null),
                    tooltip: 'Clear reminder',
                  ),
                Icon(Icons.notifications, color: _selectedColor),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorSectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  const _EditorSectionCard({
    required this.title,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
