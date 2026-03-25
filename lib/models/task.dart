enum TaskStatus { todo, inProgress, done }

class Task {
  String title;
  String description;
  DateTime dueDate;
  TaskStatus status;
  Task? blockedBy;

  Task({
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedBy,
  });
}