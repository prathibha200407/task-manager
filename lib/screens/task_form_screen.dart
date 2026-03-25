import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskFormScreen extends StatefulWidget {
  final Function(Task) onSave;
  final List<Task> tasks;
  final Task? existingTask;

  const TaskFormScreen({
    super.key,
    required this.onSave,
    required this.tasks,
    this.existingTask,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  TaskStatus _status = TaskStatus.todo;
  DateTime _dueDate = DateTime.now();
  Task? _blockedBy;

  // ✅ Draft storage
  static String draftTitle = "";
  static String draftDesc = "";

  // ✅ Loading state
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingTask != null) {
      // EDIT MODE
      _titleController.text = widget.existingTask!.title;
      _descController.text = widget.existingTask!.description;
      _status = widget.existingTask!.status;
      _dueDate = widget.existingTask!.dueDate;
      _blockedBy = widget.existingTask!.blockedBy;
    } else {
      // NEW TASK → Load draft
      _titleController.text = draftTitle;
      _descController.text = draftDesc;
    }

    // Save draft automatically
    _titleController.addListener(() {
      draftTitle = _titleController.text;
    });

    _descController.addListener(() {
      draftDesc = _descController.text;
    });
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  // ✅ Save with delay + loading
  void _saveTask() async {
    if (_titleController.text.isEmpty || isLoading) return;

    setState(() {
      isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    final task = Task(
      title: _titleController.text,
      description: _descController.text,
      dueDate: _dueDate,
      status: _status,
      blockedBy: _blockedBy,
    );

    widget.onSave(task);

    // Clear draft after saving
    draftTitle = "";
    draftDesc = "";

    setState(() {
      isLoading = false;
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingTask == null ? "Add Task" : "Edit Task",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Title
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Description
              TextField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // Status
              DropdownButtonFormField<TaskStatus>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _status = value!;
                  });
                },
                items: TaskStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Due Date
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Due: ${_dueDate.toLocal().toString().split(' ')[0]}",
                  ),
                  ElevatedButton(
                    onPressed: _pickDate,
                    child: const Text("Select Date"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Blocked By
              DropdownButtonFormField<Task?>(
                decoration: const InputDecoration(
                  labelText: "Blocked By (optional)",
                  border: OutlineInputBorder(),
                ),
                value: _blockedBy,
                onChanged: (value) {
                  setState(() {
                    _blockedBy = value;
                  });
                },
                items: widget.tasks.map((task) {
                  return DropdownMenuItem(
                    value: task,
                    child: Text(task.title),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              // Save Button with loading
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveTask,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text("Save Task"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}