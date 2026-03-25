import 'package:flutter/material.dart';
import 'models/task.dart';
import 'screens/task_form_screen.dart';

void main() {
  runApp(const TaskApp());
}

class TaskApp extends StatelessWidget {
  const TaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

  String searchQuery = "";
  TaskStatus? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final filteredTasks = tasks.where((task) {
      final matchesSearch =
          task.title.toLowerCase().contains(searchQuery);

      final matchesStatus =
          selectedStatus == null || task.status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Task Manager")),

      body: Column(
        children: [
          // 🔍 Search
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search tasks...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // 🎯 Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonFormField<TaskStatus?>(
              value: selectedStatus,
              hint: const Text("Filter by status"),
              onChanged: (value) {
                setState(() {
                  selectedStatus = value;
                });
              },
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text("All"),
                ),
                ...TaskStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name),
                  );
                }).toList(),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 📋 Task List
          Expanded(
            child: filteredTasks.isEmpty
                ? const Center(child: Text("No tasks found"))
                : ListView.builder(
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];

                      final isBlocked = task.blockedBy != null &&
                          task.blockedBy!.status != TaskStatus.done;

                      return Card(
                        color: isBlocked ? Colors.grey[300] : Colors.white,
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(
                            task.title,
                            style: TextStyle(
                              color: isBlocked
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            "${task.description}\nDue: ${task.dueDate.toLocal().toString().split(' ')[0]}",
                          ),

                          // ✅ EDIT + DELETE
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✏️ Edit
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () async {
                                  final indexInMain =
                                      tasks.indexOf(task);

                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          TaskFormScreen(
                                        tasks: tasks,
                                        existingTask: task,
                                        onSave: (updatedTask) {
                                          setState(() {
                                            tasks[indexInMain] =
                                                updatedTask;
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // 🗑 Delete
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    tasks.remove(task);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskFormScreen(
                tasks: tasks,
                existingTask: null,
                onSave: (task) {
                  setState(() {
                    tasks.add(task);
                  });
                },
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}