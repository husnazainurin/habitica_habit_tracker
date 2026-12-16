import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  // Simple icon and color options (similar to your previous version)
  final List<IconData> _icons = const [
    Icons.local_drink,
    Icons.fitness_center,
    Icons.menu_book,
    Icons.bedtime,
    Icons.eco,
    Icons.directions_run,
  ];

  final List<Color> _colors = const [
    Color(0xFF561C24), // Maroon
    Colors.blue,
    Colors.deepPurple,
    Colors.orange,
    Colors.green,
    Colors.teal,
  ];

  int _selectedIconIndex = 0;
  int _selectedColorIndex = 1; // Defaults to blue like your latest code
  TimeOfDay? _reminder;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 8, minute: 30),
    );
    if (picked != null && mounted) {
      setState(() => _reminder = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final habit = Habit(
      name: _nameCtrl.text.trim(),
      icon: _icons[_selectedIconIndex],
      color: _colors[_selectedColorIndex],
      reminder: _reminder != null ? [_reminder!] : null,
    );

    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _colors[_selectedColorIndex];

    return AlertDialog(
      title: const Text('Add a habit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Habit Name
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Habit Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a habit name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. Icon Picker
              const Text(
                'Icon',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_icons.length, (index) {
                  final isSelected = index == _selectedIconIndex;
                  return ChoiceChip(
                    label: Icon(
                      _icons[index],
                      size: 20,
                      color: isSelected ? activeColor : Colors.black87,
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedIconIndex = index);
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),

              // 3. Color Picker
              const Text(
                'Color',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_colors.length, (index) {
                  final color = _colors[index];
                  final isSelected = index == _selectedColorIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorIndex = index),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: color,
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),

              // 4. Reminder Time
              const Text(
                'Reminder',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _reminder != null
                          ? _reminder!.format(context)
                          : 'No reminder',
                    ),
                  ),
                  TextButton(
                    onPressed: _pickTime,
                    child: Text(_reminder != null ? 'Change' : 'Pick Time'),
                  ),
                  if (_reminder != null)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _reminder = null),
                      tooltip: 'Clear reminder',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Add Habit')),
      ],
    );
  }
}
