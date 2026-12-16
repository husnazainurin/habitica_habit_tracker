import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  String _nickname = 'Guest User';
  String _fullName = 'Alex Tan';
  String _bio = 'Wanna keep healthy and strong';
  String _gender = 'Female';
  String _heightCm = '170';
  String _weightKg = '65';
  String _age = '24';

  String _waterGoalLiters = '2.0';
  String _sleepGoalHours = '8';
  String _activeGoalMinutes = '30';

  Uint8List? _profileImageBytes;

  final _nicknameCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();

  final _waterCtrl = TextEditingController();
  final _sleepCtrl = TextEditingController();
  final _activeCtrl = TextEditingController();

  final List<String> _genderOptions = [
    'Female',
    'Male',
  ];

  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  void _syncControllers() {
    _nicknameCtrl.text = _nickname;
    _fullNameCtrl.text = _fullName;
    _bioCtrl.text = _bio;
    _heightCtrl.text = _heightCm;
    _weightCtrl.text = _weightKg;
    _ageCtrl.text = _age;
    _waterCtrl.text = _waterGoalLiters;
    _sleepCtrl.text = _sleepGoalHours;
    _activeCtrl.text = _activeGoalMinutes;
  }

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _fullNameCtrl.dispose();
    _bioCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    _waterCtrl.dispose();
    _sleepCtrl.dispose();
    _activeCtrl.dispose();
    super.dispose();
  }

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
          _profileImageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint('Image pick failed: $e');
    }
  }

  void _toggleEdit() {
    setState(() {
      if (_editing) {
        final nextNickname = _nicknameCtrl.text.trim();
        final nextFullName = _fullNameCtrl.text.trim();
        final nextBio = _bioCtrl.text.trim();

        _nickname = nextNickname.isEmpty ? 'Guest User' : nextNickname;
        _fullName = nextFullName;
        _bio = nextBio.isEmpty ? 'Wanna keep healthy and strong' : nextBio;
        _heightCm = _heightCtrl.text.trim();
        _weightKg = _weightCtrl.text.trim();
        _age = _ageCtrl.text.trim();

        _waterGoalLiters = _waterCtrl.text.trim();
        _sleepGoalHours = _sleepCtrl.text.trim();
        _activeGoalMinutes = _activeCtrl.text.trim();
      } else {
        _syncControllers();
      }
      _editing = !_editing;
    });
  }

  ImageProvider _avatarProvider() {
    if (_profileImageBytes != null) {
      return MemoryImage(_profileImageBytes!);
    }
    return const NetworkImage('https://picsum.photos/200');
  }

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
    final colorScheme = theme.colorScheme;
    final bmi = _calculateBmi();

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      backgroundImage: _avatarProvider(),
                      onBackgroundImageError: (exception, stackTrace) {
                        debugPrint('Drawer avatar load error: $exception');
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _nickname,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_fullName.isNotEmpty)
                      Text(
                        _fullName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'Appearance',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SwitchListTile(
                secondary: Icon(
                  widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Dark Mode'),
                subtitle: Text(widget.isDarkMode ? 'On' : 'Off'),
                value: widget.isDarkMode,
                onChanged: widget.onThemeChanged,
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_editing ? Icons.check : Icons.edit),
            tooltip: _editing ? 'Save Profile' : 'Edit Profile',
            onPressed: _toggleEdit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: colorScheme.primaryContainer,
                    backgroundImage: _avatarProvider(),
                    onBackgroundImageError: (exception, stackTrace) {
                      debugPrint('Avatar load error: $exception');
                    },
                  ),
                  if (_editing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(20),
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: colorScheme.primary,
                          child: Icon(
                            Icons.camera_alt,
                            size: 17,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_editing) ...[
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
              Text('Demographics', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _gender,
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
                    setState(() => _gender = value);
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
              Text('Daily Goals & Targets', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              TextField(
                controller: _waterCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Water Intake (L)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.water_drop_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _sleepCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Sleep (hrs)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.bedtime_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _activeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Active (min)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.directions_run),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _toggleEdit,
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              ),
            ] else ...[
              Text(
                _nickname,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (_fullName.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  _fullName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bio',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(_bio),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Demographics', style: theme.textTheme.titleMedium),
                      const Divider(height: 20),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Goals & Targets',
                        style: theme.textTheme.titleMedium,
                      ),
                      const Divider(height: 20),
                      _DemoRow(
                        label: 'Water Intake',
                        value: _waterGoalLiters.isEmpty
                            ? '-'
                            : '$_waterGoalLiters L',
                      ),
                      _DemoRow(
                        label: 'Sleep Target',
                        value: _sleepGoalHours.isEmpty
                            ? '-'
                            : '$_sleepGoalHours hrs',
                      ),
                      _DemoRow(
                        label: 'Active Time',
                        value: _activeGoalMinutes.isEmpty
                            ? '-'
                            : '$_activeGoalMinutes min',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health Metrics',
                        style: theme.textTheme.titleMedium,
                      ),
                      const Divider(height: 20),
                      _DemoRow(
                        label: 'BMI',
                        value: bmi == null
                            ? '-'
                            : '${bmi.toStringAsFixed(1)} (${_bmiCategory(bmi)})',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Note: BMI is a basic estimate based on height and weight and does not account for body composition, muscle mass, or overall health.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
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

class _DemoRow extends StatelessWidget {
  const _DemoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final labelColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: labelColor)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

