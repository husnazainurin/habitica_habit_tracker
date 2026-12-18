import 'dart:typed_data'; // Provides Uint8List for storing raw image bytes in memory

import 'package:flutter/material.dart'; // Core Flutter Material Design UI widgets and theming
import 'package:habitica_habit_tracker/data/habits.dart'; // Imports sampleHabits list
import 'package:habitica_habit_tracker/models/habit.dart'; // Imports Habit model
import 'package:habitica_habit_tracker/models/profile_update.dart'; // ProfileUpdate model & storage
import 'package:image_picker/image_picker.dart'; // Package for picking images from gallery or camera
import 'package:habitica_habit_tracker/services/storage_service.dart';


// ============================================================================
// 1. PROFILE SCREEN WIDGET (Stateful entry point)
// ============================================================================
class ProfileScreen extends StatefulWidget {
  ProfileScreen({
    super.key,
    required this.isDarkMode, // Current dark/light theme state passed from parent
    required this.onThemeChanged, // Callback to toggle app theme mode
    List<Habit>? habits, // Optional live habits list; defaults to sampleHabits
    this.remindersEnabled, // Optional external reminder state
    this.onRemindersChanged, // Optional callback when reminders switch changes
  }) : habits = habits ?? sampleHabits;

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final List<Habit> habits;
  final bool? remindersEnabled;
  final ValueChanged<bool>? onRemindersChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// ============================================================================
// 2. PROFILE SCREEN STATE (Persistence, draft editing, cancel logic, and UI)
// ============================================================================
class _ProfileScreenState extends State<ProfileScreen> {
  // ImagePicker instance used to select a photo from the device gallery
  final ImagePicker _picker = ImagePicker();

  // Persistence helper backed by SharedPreferencesAsync
  final LocalStorage _storage = LocalStorage();

  // --- Saved Profile State (hydrated from storage on startup/hot restart) ---
  ProfileUpdate _profile = const ProfileUpdate();

  // --- Reminder Toggle State ---
  late bool _remindersEnabled;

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

  // Tracks whether the profile info is currently in edit mode
  bool _editing = false;

  // Tracks initial load from local storage
  bool _isLoadingProfile = true;

  @override
  void initState() {
    super.initState();
    _remindersEnabled = widget.remindersEnabled ?? true;
    _syncControllers();
   
    _storage.loadProfile().then((items) {
    if (!mounted) return;
    setState(() {
      _profile = items;
      _isLoadingProfile = false;
      _syncControllers();
    });
  });
    //_dailyLogs = List.of(sampleLogs);
    
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.remindersEnabled != null &&
        widget.remindersEnabled != oldWidget.remindersEnabled) {
      _remindersEnabled = widget.remindersEnabled!;
    }
  }

  // Copies saved values into text controllers and draft variables
  void _syncControllers() {
    _nicknameCtrl.text = _profile.nickname;
    _fullNameCtrl.text = _profile.fullName;
    _bioCtrl.text = _profile.bio;
    _heightCtrl.text = _profile.heightCm;
    _weightCtrl.text = _profile.weightKg;
    _ageCtrl.text = _profile.age;

    _draftGender = _profile.gender;
    _draftProfileImageBytes = _profile.profileImageBytes;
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

  // Counts how many habits have at least one reminder time scheduled
  int _habitsWithRemindersCount() {
    return widget.habits
        .where((habit) => habit.reminder != null && habit.reminder!.isNotEmpty)
        .length;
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

  // Enters edit mode or saves & persists edited values into permanent state
  // Enters edit mode or saves & persists edited values into permanent state
 // Enters edit mode or saves & persists edited values into LocalStorage
  Future<void> _toggleEdit() async {
    if (_editing) {
      final nextNickname = _nicknameCtrl.text.trim();
      final nextFullName = _fullNameCtrl.text.trim();
      final nextBio = _bioCtrl.text.trim();

      final updated = ProfileUpdate(
        nickname: nextNickname.isEmpty ? 'Guest User' : nextNickname,
        fullName: nextFullName,
        bio: nextBio.isEmpty ? 'Wanna keep healthy and strong' : nextBio,
        gender: _draftGender,
        heightCm: _heightCtrl.text.trim(),
        weightKg: _weightCtrl.text.trim(),
        age: _ageCtrl.text.trim(),
        profileImageBytes: _draftProfileImageBytes,
      );

      try {
        await _storage.saveProfile(updated);

        if (!mounted) return;
        setState(() {
          _profile = updated;
          _editing = false;
        });
      } catch (e) {
        debugPrint('Failed to save profile: $e');
      }
    } else {
      setState(() {
        _syncControllers();
        _editing = true;
      });
    }
  }

  // Discards unsaved edits by restoring saved values and exiting edit mode
  void _cancelEdit() {
    setState(() {
      _syncControllers();
      _editing = false;
    });
  }

  // Returns draft image while editing, saved image in view mode, or fallback network avatar
  ImageProvider _avatarProvider() {
    final activeBytes =
        _editing ? _draftProfileImageBytes : _profile.profileImageBytes;
    if (activeBytes != null) {
      return MemoryImage(activeBytes);
    }
    return const NetworkImage('https://picsum.photos/200');
  }

  // Calculates Body Mass Index (BMI = weight in kg / height in meters squared)
  double? _calculateBmi() {
    final heightVal = double.tryParse(_profile.heightCm);
    final weightVal = double.tryParse(_profile.weightKg);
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
    final colorScheme = theme.colorScheme;
    final bmi = _calculateBmi();
    final scheduledCount = _habitsWithRemindersCount();
    final totalCount = widget.habits.length;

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
      body: _isLoadingProfile
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                                  color: Color.fromARGB(255, 0, 0, 0),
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
                      items: ProfileUpdate.genderOptions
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
                            icon: const Icon(
                              Icons.save,
                              color: Color.fromARGB(255, 0, 0, 0),
                            ),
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
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              backgroundImage: _avatarProvider(),
                              onBackgroundImageError: (exception, stackTrace) {
                                debugPrint('Avatar load error: $exception');
                              },
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _profile.nickname,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 0, 0, 0),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_profile.fullName.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                _profile.fullName,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: const Color.fromARGB(255, 0, 0, 0)
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                            Divider(
                              height: 24,
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            Text(
                              _profile.bio,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: const Color.fromARGB(255, 0, 0, 0),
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
                              'Personal Info',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 0, 0, 0),
                              ),
                            ),
                            Divider(
                              height: 20,
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            _DemoRow(label: 'Gender', value: _profile.gender),
                            _DemoRow(
                              label: 'Height',
                              value: _profile.heightCm.isEmpty
                                  ? '-'
                                  : '${_profile.heightCm} cm',
                            ),
                            _DemoRow(
                              label: 'Weight',
                              value: _profile.weightKg.isEmpty
                                  ? '-'
                                  : '${_profile.weightKg} kg',
                            ),
                            _DemoRow(
                              label: 'Age',
                              value: _profile.age.isEmpty
                                  ? '-'
                                  : '${_profile.age} yrs',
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
                                color: const Color.fromARGB(255, 0, 0, 0)
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ==============================================================
                    // 3. DEVICE PERMISSIONS (Dark Mode & Reminders On/Off)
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

                            // 2. Reminders (simple on/off linked to habits)
                            _PermissionRow(
                              icon: Icons.notifications_none_outlined,
                              title: 'Reminders',
                              subtitle: _remindersEnabled
                                  ? 'Reminder On ($scheduledCount/$totalCount habits)'
                                  : 'Reminder Off',
                              value: _remindersEnabled,
                              onChanged: (val) {
                                setState(() => _remindersEnabled = val);
                                widget.onRemindersChanged?.call(val);
                              },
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
            style: TextStyle(
              color: const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.85),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color.fromARGB(255, 0, 0, 0),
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
            child: Icon(
              icon,
              size: 20,
              color: const Color.fromARGB(255, 0, 0, 0),
            ),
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
                    color: const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.8),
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