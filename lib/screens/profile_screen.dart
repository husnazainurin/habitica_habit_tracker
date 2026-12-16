import 'dart:typed_data'; // Provides Uint8List for storing raw image bytes in memory

import 'package:flutter/material.dart'; // Core Flutter Material Design UI widgets and theming
import 'package:image_picker/image_picker.dart'; // Package for picking images from gallery or camera

// ============================================================================
// 1. PROFILE SCREEN WIDGET (Stateful entry point)
// ============================================================================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.isDarkMode, // Current dark/light theme state passed from parent
    required this.onThemeChanged, // Callback to toggle app theme mode
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// ============================================================================
// 2. PROFILE SCREEN STATE (Data, controllers, edit/cancel logic, and UI)
// ============================================================================
class _ProfileScreenState extends State<ProfileScreen> {
  // ImagePicker instance used to select a photo from the device gallery
  final ImagePicker _picker = ImagePicker();

  // --- Saved Profile State ---
  String _nickname = 'Guest User';
  String _fullName = 'Alex Tan';
  String _bio = 'Wanna keep healthy and strong';
  String _gender = 'Female';
  String _heightCm = '170';
  String _weightKg = '65';
  String _age = '24';

  // --- Permissions & Habit Reminders ---
  bool _waterReminderEnabled = true;
  int _waterReminderMinutes = 60; // Remind every 60 minutes by default

  bool _sleepReminderEnabled = true;
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 0); // 11:00 PM default

  Uint8List? _profileImageBytes; // Saved profile picture bytes

  // --- Temporary Draft State (held until Save is pressed; discarded on Cancel) ---
  late String _draftGender;
  Uint8List? _draftProfileImageBytes;

  // --- Text Editing Controllers for Profile & Demographics Form Inputs ---
  final _nicknameCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  // Available options for the gender dropdown
  final List<String> _genderOptions = [
    'Female',
    'Male',
  ];

  // Tracks whether the profile info is currently in edit mode
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  // Copies saved values into text controllers and draft variables
  void _syncControllers() {
    _nicknameCtrl.text = _nickname;
    _fullNameCtrl.text = _fullName;
    _bioCtrl.text = _bio;
    _heightCtrl.text = _heightCm;
    _weightCtrl.text = _weightKg;
    _ageCtrl.text = _age;

    _draftGender = _gender;
    _draftProfileImageBytes = _profileImageBytes;
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _fullNameCtrl.dispose();
    _bioCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  // Opens gallery, reads selected image as bytes, and stores in draft image state
  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (!mounted) return;
        setState(() {
          _draftProfileImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Image pick failed: $e');
    }
  }

  // Enters edit mode or saves edited values back into permanent state
  void _toggleEdit() {
    setState(() {
      if (_editing) {
        final nextNickname = _nicknameCtrl.text.trim();
        final nextFullName = _fullNameCtrl.text.trim();
        final nextBio = _bioCtrl.text.trim();

        _nickname = nextNickname.isEmpty ? 'Guest User' : nextNickname;
        _fullName = nextFullName;
        _bio = nextBio.isEmpty ? 'Wanna keep healthy and strong' : nextBio;
        _gender = _draftGender;
        _profileImageBytes = _draftProfileImageBytes;

        _heightCm = _heightCtrl.text.trim();
        _weightKg = _weightCtrl.text.trim();
        _age = _ageCtrl.text.trim();
      } else {
        _syncControllers();
      }
      _editing = !_editing;
    });
  }

  // Discards unsaved edits by restoring saved values and exiting edit mode
  void _cancelEdit() {
    setState(() {
      _syncControllers();
      _editing = false;
    });
  }

  // Opens a dialog letting the user pick how many minutes to be reminded for water
  Future<void> _pickMinuteInterval({
    required String title,
    required int currentMinutes,
    required ValueChanged<int> onSelected,
  }) async {
    int tempMinutes = currentMinutes;
    final List<int> presets = [15, 30, 45, 60, 90, 120];

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '$tempMinutes min',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: tempMinutes.toDouble(),
                    min: 5,
                    max: 120,
                    divisions: 23,
                    label: '$tempMinutes min',
                    activeColor: colorScheme.primary,
                    onChanged: (val) {
                      setDialogState(() => tempMinutes = val.round());
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: presets.map((m) {
                      final selected = tempMinutes == m;
                      return ChoiceChip(
                        label: Text('$m min'),
                        selected: selected,
                        selectedColor: colorScheme.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setDialogState(() => tempMinutes = m);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    onSelected(tempMinutes);
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Set'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Opens TimePicker so the user can choose what time they have to sleep
  Future<void> _pickSleepTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _sleepTime,
      helpText: 'Select your target sleep time',
    );
    if (picked != null) {
      setState(() {
        _sleepTime = picked;
      });
    }
  }

  // Returns draft image while editing, saved image in view mode, or fallback network avatar
  ImageProvider _avatarProvider() {
    final activeBytes =
        _editing ? _draftProfileImageBytes : _profileImageBytes;
    if (activeBytes != null) {
      return MemoryImage(activeBytes);
    }
    return const NetworkImage('https://picsum.photos/200');
  }

  // Calculates Body Mass Index (BMI = weight in kg / height in meters squared)
  double? _calculateBmi() {
    final heightVal = double.tryParse(_heightCm);
    final weightVal = double.tryParse(_weightKg);
    if (heightVal == null ||
        weightVal == null ||
        heightVal <= 0 ||
        weightVal <= 0) {
      return null;
    }
    final heightMeters = heightVal / 100.0;
    return weightVal / (heightMeters * heightMeters);
  }

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final bmi = _calculateBmi();

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return Scaffold(
      // --- Top App Bar ---
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        actions: [
          if (_editing)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel Changes',
              onPressed: _cancelEdit,
            ),
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            tooltip: _editing ? 'Save Profile' : 'Edit Profile',
            onPressed: _toggleEdit,
          ),
        ],
      ),

      // --- Scrollable Screen Body ---
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_editing) ...[
              // ==============================================================
              // EDIT MODE FORM (Profile Identity & Demographics)
              // ==============================================================
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor:
                          colorScheme.primary.withValues(alpha: 0.15),
                      backgroundImage: _avatarProvider(),
                      onBackgroundImageError: (exception, stackTrace) {
                        debugPrint('Avatar load error: $exception');
                      },
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(20),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: colorScheme.primary,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _nicknameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nickname',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _fullNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bioCtrl,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Demographics edit inputs
              Text('Demographics', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _draftGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.wc),
                ),
                items: _genderOptions
                    .map(
                      (g) => DropdownMenuItem(
                        value: g,
                        child: Text(g),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _draftGender = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _heightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Height (cm)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
              ),
              const SizedBox(height: 20),

              // Action buttons at bottom of edit form: Cancel & Save
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cancelEdit,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _toggleEdit,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // ==============================================================
              // 1. UNIFIED PROFILE BOX (Avatar + Nickname + Full Name + Bio)
              // ==============================================================
              Card(
                elevation: 0,
                color: colorScheme.primary,
                shape: cardShape,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        backgroundImage: _avatarProvider(),
                        onBackgroundImageError: (exception, stackTrace) {
                          debugPrint('Avatar load error: $exception');
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _nickname,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_fullName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          _fullName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      Divider(
                        height: 24,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      Text(
                        _bio,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==============================================================
              // 2. DEMOGRAPHICS & HEALTH METRICS (First section below profile)
              // ==============================================================
              Card(
                elevation: 0,
                color: colorScheme.primary,
                shape: cardShape,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Demographics & BMI',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Divider(
                        height: 20,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      _DemoRow(label: 'Gender', value: _gender),
                      _DemoRow(
                        label: 'Height',
                        value: _heightCm.isEmpty ? '-' : '$_heightCm cm',
                      ),
                      _DemoRow(
                        label: 'Weight',
                        value: _weightKg.isEmpty ? '-' : '$_weightKg kg',
                      ),
                      _DemoRow(
                        label: 'Age',
                        value: _age.isEmpty ? '-' : '$_age yrs',
                      ),
                      _DemoRow(
                        label: 'BMI',
                        value: bmi == null
                            ? '-'
                            : '${bmi.toStringAsFixed(1)} (${_bmiCategory(bmi)})',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Note: BMI is a basic estimate based on height and weight and does not account for body composition or muscle mass.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==============================================================
              // 3. DEVICE PERMISSIONS (Dark Mode, Water Minutes & Sleep Time)
              // ==============================================================
              Text(
                'Device Permissions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                color: colorScheme.primary,
                shape: cardShape,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      // 1. Dark Mode
                      _PermissionRow(
                        icon: widget.isDarkMode
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        title: 'Dark Mode',
                        subtitle: widget.isDarkMode
                            ? 'Dark theme active'
                            : 'Light theme active',
                        value: widget.isDarkMode,
                        onChanged: widget.onThemeChanged,
                      ),
                      Divider(
                        height: 1,
                        indent: 68,
                        endIndent: 16,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),

                      // 2. Water Tracking Reminder (user picks minutes)
                      _PermissionRow(
                        icon: Icons.water_drop_outlined,
                        title: 'Water Tracking Reminder',
                        subtitle: _waterReminderEnabled
                            ? 'Remind every $_waterReminderMinutes min (tap badge to change)'
                            : 'Water tracking reminder off',
                        value: _waterReminderEnabled,
                        onChanged: (val) =>
                            setState(() => _waterReminderEnabled = val),
                        trailingExtra: _waterReminderEnabled
                            ? InkWell(
                                onTap: () => _pickMinuteInterval(
                                  title: 'Water Reminder Minutes',
                                  currentMinutes: _waterReminderMinutes,
                                  onSelected: (mins) => setState(
                                    () => _waterReminderMinutes = mins,
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$_waterReminderMinutes min',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                      Divider(
                        height: 1,
                        indent: 68,
                        endIndent: 16,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),

                      // 3. Sleeping Time Reminder (user picks sleep time)
                      _PermissionRow(
                        icon: Icons.bedtime_outlined,
                        title: 'Sleeping Time Reminder',
                        subtitle: _sleepReminderEnabled
                            ? 'Sleep at ${_sleepTime.format(context)} (tap time to change)'
                            : 'Sleeping time reminder off',
                        value: _sleepReminderEnabled,
                        onChanged: (val) =>
                            setState(() => _sleepReminderEnabled = val),
                        trailingExtra: _sleepReminderEnabled
                            ? InkWell(
                                onTap: _pickSleepTime,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _sleepTime.format(context),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. REUSABLE HELPER WIDGETS
// ============================================================================

/// Key-value row for displaying demographic metrics inside a primary-colored box
class _DemoRow extends StatelessWidget {
  const _DemoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Permission row inside a primary-colored box using white text and icons
class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.trailingExtra,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? trailingExtra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          if (trailingExtra != null) ...[
            const SizedBox(width: 8),
            trailingExtra!,
          ],
          const SizedBox(width: 4),
          Switch(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.white.withValues(alpha: 0.35),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}