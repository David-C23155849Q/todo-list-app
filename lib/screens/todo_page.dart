import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_storage.dart';
import '../widgets/task_tile.dart';
import '../services/notification_service.dart';
import 'add_task_sheet.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List<Task> tasks = [];
  String searchText = '';
  String filterCategory = 'All';
  String _currentQuote = "";

  final List<String> filterCategories = ['All', 'General', 'Work', 'School', 'Personal', 'Shopping'];
  final List<String> _quotes = [
    "Small steps, big leaps. Keep hopping!",
    "A task done is a victory won.",
    "Your future self will thank you for today.",
    "Focus on the progress, not the perfection.",
    "One carrot at a time, one task at a time."
  ];

  @override
  void initState() {
    super.initState();
    _currentQuote = (_quotes..shuffle()).first;
    loadTasks();
  }

  Future<void> loadTasks() async {
    final loadedTasks = await TaskStorage.loadTasks();
    setState(() => tasks = loadedTasks);
  }

  void deleteTask(int index) {
    NotificationService.cancel(tasks[index].id);
    setState(() => tasks.removeAt(index));
    TaskStorage.saveTasks(tasks);
  }

  void toggleTask(int index, bool? value) {
    setState(() => tasks[index].isCompleted = value ?? false);
    TaskStorage.saveTasks(tasks);
  }

  void _openAddTaskSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(onTaskAdded: loadTasks),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final completed = tasks.where((t) => t.isCompleted).length;
    final filtered = tasks.where((t) => t.title.toLowerCase().contains(searchText.toLowerCase()) &&
        (filterCategory == 'All' || t.category == filterCategory)).toList();

    return Scaffold(
      backgroundColor: cs.surfaceContainerLow,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            pinned: true,
            backgroundColor: cs.surfaceContainerLow,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  // Uses your logo.png instead of an icon
                  foregroundImage: const AssetImage('assets/logo.png'),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text('My Tasks', style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w800)),
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(children: [
              _buildProgressCard(cs, completed),
              _buildSearchBar(cs),
              _buildFilterChips(),
            ]),
          ),
          filtered.isEmpty
              ? SliverFillRemaining(child: _buildEmptyState(cs))
              : SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                  child: TaskTile(
                    task: filtered[i],
                    index: tasks.indexOf(filtered[i]),
                    onToggle: (v) => toggleTask(tasks.indexOf(filtered[i]), v),
                    onDelete: () => deleteTask(tasks.indexOf(filtered[i])),
                  ),
                ),
              ),
              childCount: filtered.length,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTaskSheet,
        icon: const Icon(Icons.add),
        label: const Text("New Task"),
      ),
    );
  }

  Widget _buildProgressCard(ColorScheme cs, int completed) => Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(20)),
    child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Progress', style: TextStyle(fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
        Text('$completed/${tasks.length}', style: TextStyle(fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
      ]),
      const SizedBox(height: 12),
      LinearProgressIndicator(value: tasks.isEmpty ? 0 : completed / tasks.length, color: cs.primary, backgroundColor: cs.surface.withOpacity(0.5), borderRadius: BorderRadius.circular(10)),
      const SizedBox(height: 16),
      Text("\"$_currentQuote\"", textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: cs.onPrimaryContainer.withOpacity(0.8))),
    ]),
  );

  Widget _buildSearchBar(ColorScheme cs) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: TextField(
      decoration: InputDecoration(hintText: 'Search tasks...', prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant), filled: true, fillColor: cs.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
      onChanged: (v) => setState(() => searchText = v),
    ),
  );

  Widget _buildFilterChips() => SizedBox(
    height: 60,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: filterCategories.map((c) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(c), selected: filterCategory == c, onSelected: (_) => setState(() => filterCategory = c)),
      )).toList(),
    ),
  );

  Widget _buildEmptyState(ColorScheme cs) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.check_circle_outline, size: 64, color: cs.outline),
      const SizedBox(height: 16),
      Text("You're all caught up!", style: TextStyle(color: cs.outline, fontSize: 16)),
    ]),
  );
}