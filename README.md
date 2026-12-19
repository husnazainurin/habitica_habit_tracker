a. How to Run it

1. git clone <repo-url>
   cd habitica_habit_tracker

2. flutter pub get

3. flutter run


b. Features and Extensions Checklist

Features:

1. [✓] Four screens minimum

2. [✓] One model class with at least 5 fields, and a list of those objects held in state

3. [✓] Full CRUD — Create (add form), Read (list + detail), Update (edit form), Delete (with a confirm dialog).

4. [✓] Data survives a restart — saved with shared_preferences (mini-guide in Section 12) or
loaded from a REST API.

5. [✓] Search or filter on the list — a TextField that filters as you type, or a filter chip / dropdown.

6. [✓] Form validation — at least 2 rules, e.g. name must not be empty, price must be a number greater than 0 (Week 5 validator).

7. [✓] One custom widget (not a screen) reused in at least 2 places — e.g. an ItemCard used on the list screen and the favourites view.

Extensions:

1. [✓] E3 - Stats card: count, total and average

2. [✓] E4 - Swipe to delete

3. [✓] E7 - Empty state: friendly icon + message when list is empty

4. [✓] E9 - Dark mode toggle


c. Contribution Table

- Nurul Husna: main.dart, shell_screen.dart, home.dart, habit.dart, model/daily_log.dart, data/daily_logs.dart, storage_service.dart, goal_add_edit_screen.dart, add_habit.dart

- Norhanim Fatihah: dashboard_screen.dart, storage_service.dart,models/daily_log.dart, models/habit.dart, data/daily_logs.dart, data/habits.dart, shell_screen.dart, main.dart

- Nurul Hidayah: profile_screen.dart, profile_update.dart

- Nurul Farah Hanim: add_habit.dart, goal_add_edit_screen.dart