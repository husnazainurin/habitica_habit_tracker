import 'package:flutter/material.dart';
import 'package:habitica_habit_tracker/models/habit.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? initialHabit;

  const AddHabitScreen({super.key, this.initialHabit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;

  // Preset icons for quick selection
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

  // Preset colors matching your theme
  final Map<String, Color> _colorOptions = const {
    'AZURE': Color(0xFF3F7BFF),
    'BLUE': Color(0xFF2196F3),
    'PURPLE': Color(0xFFAB47BC),
    'ORANGE': Color(0xFFFF7043),
    'GREEN': Color(0xFF43A047),
    'TEAL': Color(0xFF00A896),
    'INDIGO': Color(0xFF5C6BC0),
    'PINK': Color(0xFFEC407A),
    'AMBER': Color(0xFFFFA000),
    'SLATE': Color(0xFF607D8B),
  };

  late int _selectedIconIndex;
  late Color _selectedColor;
  TimeOfDay? _reminder;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialHabit;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _qtyCtrl = TextEditingController(text: initial?.quantity.toString() ?? '');

    final iconIdx = initial != null ? _icons.indexOf(initial.icon) : 0;
    _selectedIconIndex = iconIdx >= 0 ? iconIdx : 0;

    _selectedColor = _colorOptions.values.firstWhere(
      (c) => c.toARGB32() == initial?.color.toARGB32(),
      orElse: () => const Color(0xFF3F7BFF),
    );

    _reminder = initial?.reminder?.firstOrNull;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  // Opens time picker for reminder
  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 8, minute: 30),
    );
    if (picked != null && mounted) {
      setState(() => _reminder = picked);
    }
  }

  // Validates form and returns Habit to caller
  void _saveHabit() {
    if (!_formKey.currentState!.validate()) return;

    final int qty = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    final int existingCount = widget.initialHabit?.count ?? 0;

    final habit = Habit(
      id: widget.initialHabit?.id,
      name: _nameCtrl.text.trim(),
      icon: _icons[_selectedIconIndex],
      color: _selectedColor,
      quantity: qty,
      count: existingCount,
      reminder: _reminder != null ? [_reminder!] : null,
      completed: existingCount >= qty,
    );

    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final reminderText = _reminder != null
        ? _reminder!.format(context)
        : 'None';

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.close,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Habit' : 'New Habit',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveHabit,
            child: Text(
              _isEditing ? 'SAVE' : 'CREATE',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. Habit Name
            _SectionCard(
              title: 'HABIT NAME',
              child: TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  hintText: 'e.g. Drink Water',
                  hintStyle: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a habit name';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),

            // 2. Icon Picker
            _SectionCard(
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
                            ? _selectedColor.withValues(alpha: 0.2)
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: selected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.surface,
                                width: 2,
                              )
                            : null,
                      ),
                      child: Icon(
                        _icons[index],
                        color: selected
                            ? _selectedColor
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 3. Color Picker
            _SectionCard(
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
                                ? Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 4. Target Quantity
            _SectionCard(
              title: 'QUANTITY',
              child: TextFormField(
                controller: _qtyCtrl,
                decoration: InputDecoration(
                  hintText: 'e.g. 5. Leaving this blank will default to 1',
                  hintStyle: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.grey),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Please enter a valid whole positive number';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),

            // 5. Reminder Time
            _SectionCard(
              title: 'REMINDER',
              onTap: _pickReminderTime,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      reminderText,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ),
                  if (_reminder != null)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () => setState(() => _reminder = null),
                      tooltip: 'Clear reminder',
                    ),
                  Icon(Icons.notifications, color: _selectedColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reusable white card container for each editor section
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  const _SectionCard({required this.title, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Theme.of(context).colorScheme.surface,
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
