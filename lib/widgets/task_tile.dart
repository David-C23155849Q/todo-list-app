import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/notification_service.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final int index;
  final Function(bool?) onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.index,
    required this.onToggle,
    required this.onDelete,
  });

  bool get isOverdue {
    if (task.reminderTime == null) return false;
    return DateTime.now().isAfter(task.reminderTime!) &&
        !task.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.title + (task.dueDate?.toString() ?? '')),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),

      child: Card(
        elevation: 4,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        child: ListTile(
          contentPadding: const EdgeInsets.all(12),

          leading: Checkbox(
            value: task.isCompleted,
            onChanged: onToggle,
          ),

          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isCompleted
                  ? TextDecoration.lineThrough
                  : null,
              fontWeight: FontWeight.w600,
              color: isOverdue ? Colors.red : null,
            ),
          ),

          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.category),

              if (task.dueDate != null)
                Text(
                  "Due: ${DateFormat('dd MMM').format(task.dueDate!)}",
                ),

              if (task.reminderTime != null)
                Text(
                  "Reminder: ${DateFormat('dd MMM, hh:mm a').format(task.reminderTime!)}",
                  style: TextStyle(
                    color: isOverdue ? Colors.red : Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              if (isOverdue)
                const Text(
                  "⚠ Overdue",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),

          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🔔 SNOOZE (FIXED)
              IconButton(
                icon: const Icon(Icons.snooze),
                onPressed: () async {
                  await NotificationService.snooze(
                    id: task.title, // ✅ FIX: use String ID
                    title: task.title,
                    minutes: 10,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Snoozed for 10 minutes"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),

              // 🗑 DELETE
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}