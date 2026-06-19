import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/task_storage.dart';
import '../services/notification_service.dart';

class AddTaskSheet extends StatefulWidget {
  final VoidCallback onTaskAdded;
  const AddTaskSheet({super.key, required this.onTaskAdded});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final controller = TextEditingController();
  String category = 'General';
  DateTime? date;
  TimeOfDay? time;
  bool repeat = false;

  void _submit() async {
    if (controller.text.isEmpty) return;
    // ... (Your existing submission logic) ...
    widget.onTaskAdded();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 24, right: 24, top: 12
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
                color: cs.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2)
            ),
          ),
          TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'What needs to be done?',
              filled: true,
              fillColor: cs.surfaceContainerHigh,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          _buildOptionTile(Icons.category, "Category", DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: category,
              items: ['General', 'Work', 'School', 'Personal', 'Shopping']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
          )),
          _buildOptionTile(Icons.calendar_today, "Due Date",
              Text(date == null ? 'Today' : DateFormat('MMM dd, yyyy').format(date!),
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              onTap: () async {
                final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100)
                );
                if (d != null) setState(() => date = d);
              }
          ),
          _buildOptionTile(Icons.alarm, "Reminder",
              Text(time == null ? 'Set Time' : time!.format(context),
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                if (t != null) setState(() => time = t);
              }
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text("Repeat Daily", style: TextStyle(fontWeight: FontWeight.w500)),
            value: repeat,
            onChanged: (v) => setState(() => repeat = v),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0
              ),
              child: const Text('Add Task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(IconData icon, String label, Widget trailing, {VoidCallback? onTap}) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: cs.primary),
      title: Text(label, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
      trailing: trailing,
      onTap: onTap,
    );
  }
}