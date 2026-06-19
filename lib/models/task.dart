import 'task_priority.dart';

class Task {
  String id;
  String title;
  bool isCompleted;
  String category;
  DateTime? dueDate;

  DateTime? reminderTime;
  bool repeatDaily;
  int snoozeMinutes;

  TaskPriority priority; // 👈 FIXED

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.category = "General",
    this.dueDate,
    this.reminderTime,
    this.repeatDaily = false,
    this.snoozeMinutes = 0,
    this.priority = TaskPriority.low,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'category': category,
      'dueDate': dueDate?.toIso8601String(),
      'reminderTime': reminderTime?.toIso8601String(),
      'repeatDaily': repeatDaily,
      'snoozeMinutes': snoozeMinutes,
      'priority': priority.name, // 👈 IMPORTANT
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      category: json['category'] ?? 'General',
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'])
          : null,
      reminderTime: json['reminderTime'] != null
          ? DateTime.parse(json['reminderTime'])
          : null,
      repeatDaily: json['repeatDaily'] ?? false,
      snoozeMinutes: json['snoozeMinutes'] ?? 0,

      priority: TaskPriorityExtension.fromString(
        json['priority'] ?? 'low',
      ),
    );
  }
}