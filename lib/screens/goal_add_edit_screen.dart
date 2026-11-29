
import 'package:flutter/material.dart';

class GoalAddEditScreen extends StatefulWidget {
  const GoalAddEditScreen({super.key});

  @override
  State<GoalAddEditScreen> createState() => _GoalAddEditScreenState();
}

class _GoalAddEditScreenState extends State<GoalAddEditScreen> {

  // List of habits
  List<Map<String, dynamic>> habits = [
    {
      'name': 'Sleeping',
      'goal': '8 hours',
      'icon': Icons.bedtime,
    },
    {
      'name': 'Water',
      'goal': '2500 ml',
      'icon': Icons.water_drop,
    },
    {
      'name': 'Workout',
      'goal': '1 hour',
      'icon': Icons.fitness_center,
    },
    {
      'name': 'Cut sugar',
      'goal': 'Reduce sugar intake',
      'icon': Icons.cake,
    },
  ];

  // Edit habit goal
  void editGoal(int index) {
    TextEditingController controller = TextEditingController(
      text: habits[index]['goal'],
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Goal'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Enter your new goal',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  habits[index]['goal'] = controller.text;
                });

                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Add new habit
  void addHabit() {
    TextEditingController nameController = TextEditingController();
    TextEditingController goalController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Habit'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: 'Habit name',
                ),
              ),

              TextField(
                controller: goalController,
                decoration: const InputDecoration(
                  hintText: 'Habit goal',
                ),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    goalController.text.isNotEmpty) {

                  setState(() {
                    habits.add({
                      'name': nameController.text,
                      'goal': goalController.text,
                      'icon': Icons.star,
                    });
                  });

                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // Delete confirmation
  Future<bool?> confirmDelete() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Habit?'),
          content: const Text(
            'Are you sure you want to delete this habit?',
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
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text('Add / Edit Habits'),
      ),

      body: ListView.builder(
        itemCount: habits.length,

        itemBuilder: (context, index) {

          return Dismissible(
            key: Key(habits[index]['name'] + index.toString()),

            direction: DismissDirection.endToStart,

            confirmDismiss: (direction) {
              return confirmDelete();
            },

            onDismissed: (direction) {
              setState(() {
                habits.removeAt(index);
              });
            },

            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),

            child: ListTile(
              title: Text(
                habits[index]['name'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(habits[index]['goal']),

              trailing: IconButton(
                icon: Icon(
                  habits[index]['icon'],
                  size: 30,
                ),

                onPressed: () {
                  editGoal(index);
                },
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addHabit,
        child: const Icon(Icons.add),
      ),
    );
  }
}
