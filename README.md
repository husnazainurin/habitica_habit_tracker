# Habitica Habit Tracker — CSCI 4311 Group Project
Section 1 · Group Sujana · Topic 7 — Topic Habit Tracker

## Members
1. Nurul Husna (2317678) — built: main.dart, shell_screen.dart, home.dart, habit.dart, model/daily_log.dart, data/daily_logs.dart, storage_service.dart, goal_add_edit_screen.dart, add_habit.dart
2. Norhanim Fatihah (2311264) — built: dashboard_screen.dart, storage_service.dart, models/daily_log.dart, models/habit.dart, data/daily_logs.dart, data/habits.dart, shell_screen.dart, main.dart
3. Nurul Hidayah (2318340) — built: profile_screen.dart, profile_update.dart, shell_screen.dart
4. Nurul Farah Hanim (2315656) — built: add_habit.dart, goal_add_edit_screen.dart

## How to run it
1. **Clone the repository**
   ```bash
   git clone
   https://github.com/husnazainurin/habitica_habit_tracker.git
   ```

2. **Navigate into the project folder**
   ```bash
   cd habitica_habit_tracker
   ```

3. **Install dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Demo videos (unlisted — total ~15 min)
| Member | Demonstrates | Link |
|---|---|---|
| Nurul Husna | list, detail, navigation | <youtube link> |
| Norhanim Fatihah |  dashboard analytics, stats card: count, total and average | https://youtu.be/9vK9xk0cZiE |
| Nurul Hidayah | profile, dark mode | https://youtu.be/NuZxo27sLB4 |
| Nurul Farah Hanim | add or edit habit, delete with confirm dialog | https://youtu.be/EsGHZmbubBc |

## Features checklist
Core spec:
1. [✓] Four screens — Five screens (HomeScreen, GoalAddEditScreen, AddHabitScreen, DashboardScreen, and ProfileScreen, navigated via ShellScreen's IndexedStack and NavigationBar).
2. [✓] One model class with 5+ fields — Habit model (id, name, icon, color, quantity, count, completed) with List<Habit> _habits held in state across HomeScreen, GoalAddEditScreen, and DashboardScreen (alongside DailyLog and ProfileUpdate).
3. [✓] Full CRUD — Create/Update in AddHabitScreen (_saveHabit), Read in HomeScreen / GoalAddEditScreen plus DetailPopup and DashboardScreen, and Delete via Dismissible with _confirmDelete (AlertDialog) in GoalAddEditScreen.
4. [✓] Data survives a restart (shared_preferences) — Persisted via LocalStorage (storage_service.dart), seeded on startup in main.dart, and reloaded on tab switches (refresh()).
5. [✓] Search / filter on the list — Not yet implemented on the habit list; DashboardScreen provides SegmentedButton<TimeRange> (Week/Month) and month switching.
6. [✓] Form validation — AddHabitScreen validates that habit name is non-empty and that quantity (if entered) parses as a valid integer (_formKey + TextFormField validators).
7. [✓] One custom widget reused in 2 places — _SectionCard in add_habit.dart (reused 4 times) and _DemoRow in profile_screen.dart (plus _StreakHero and DetailPopup in home.dart).

Extensions:
1. [✓] E3 - Stats card: count, total and average
2. [✓] E4 - Swipe to delete + confirm dialog
3. [✓] E7 - Empty state: friendly icon + message when list is empty
4. [✓] E9 - Dark mode toggle

## Contribution table
| Member | Built |
|---|---|
| Nurul Husna | main.dart, shell_screen.dart, home.dart, habit.dart, model/daily_log.dart, data/daily_logs.dart, storage_service.dart, goal_add_edit_screen.dart, add_habit.dart |
| Norhanim Fatihah | dashboard_screen.dart, storage_service.dart, models/daily_log.dart, models/habit.dart, data/daily_logs.dart, data/habits.dart, shell_screen.dart, main.dart |
| Nurul Hidayah | profile_screen.dart, profile_update.dart, shell_screen.dart |
| Nurul Farah Hanim | add_habit.dart, goal_add_edit_screen.dart |
