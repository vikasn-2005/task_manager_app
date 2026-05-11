// lib/screens/home_screen.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/quote_model.dart';
import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/quote_service.dart';
import '../services/task_service.dart';
import '../utils/app_theme.dart';
import '../widgets/quote_card.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _taskService = TaskService();
  final _quoteService = QuoteService();

  late TabController _tabController;
  String _filter = 'all';
  Quote? _quote;
  bool _quoteLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _filter =
          ['all', 'pending', 'completed'][_tabController.index];
        });
      }
    });
    _loadQuote();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadQuote() async {
    setState(() => _quoteLoading = true);
    final quote = await _quoteService.fetchRandomQuote();
    if (mounted) {
      setState(() {
        _quote = quote;
        _quoteLoading = false;
      });
    }
  }

  List<Task> _filterTasks(List<Task> tasks) {
    if (_filter == 'pending') return tasks.where((t) => !t.isCompleted).toList();
    if (_filter == 'completed') return tasks.where((t) => t.isCompleted).toList();
    return tasks;
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.danger),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _authService.logout();
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _taskService.deleteTask(task.id);
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.user.email!.split('@').first;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TaskFlow',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary)),
            Text('Hello, $displayName 👋',
                style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w400)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
            tooltip: 'Sign Out',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: StreamBuilder<List<Task>>(
        stream: _taskService.getTasksStream(widget.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}',
                  style: const TextStyle(color: AppTheme.textSecondary)),
            );
          }

          final allTasks = snapshot.data ?? [];
          final tasks = _filterTasks(allTasks);
          final pendingCount = allTasks.where((t) => !t.isCompleted).length;
          final completedCount = allTasks.where((t) => t.isCompleted).length;

          return CustomScrollView(
            slivers: [
              // Quote + Stats
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    // Quote card
                    QuoteCard(
                      quote: _quote,
                      isLoading: _quoteLoading,
                      onRefresh: _loadQuote,
                    ),
                    const SizedBox(height: 16),

                    // Stats row
                    Row(children: [
                      _StatChip(
                          label: 'Total',
                          count: allTasks.length,
                          color: AppTheme.primary,
                          icon: Icons.list_alt_rounded),
                      const SizedBox(width: 10),
                      _StatChip(
                          label: 'Pending',
                          count: pendingCount,
                          color: AppTheme.warning,
                          icon: Icons.hourglass_empty_rounded),
                      const SizedBox(width: 10),
                      _StatChip(
                          label: 'Done',
                          count: completedCount,
                          color: AppTheme.success,
                          icon: Icons.check_circle_outline_rounded),
                    ]),
                  ]),
                ),
              ),

              // Empty state
              if (tasks.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_task_rounded,
                            size: 64, color: AppTheme.border),
                        const SizedBox(height: 16),
                        Text(
                          _filter == 'all'
                              ? 'No tasks yet'
                              : _filter == 'pending'
                              ? 'No pending tasks'
                              : 'No completed tasks',
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500),
                        ),
                        if (_filter == 'all') ...[
                          const SizedBox(height: 8),
                          const Text('Tap + to add your first task',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14)),
                        ],
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                      final task = tasks[i];
                      return TaskCard(
                        key: ValueKey(task.id),
                        task: task,
                        onToggle: () =>
                            _taskService.toggleTaskStatus(task),
                        onEdit: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskFormScreen(
                                task: task, userId: widget.user.uid),
                          ),
                        ),
                        onDelete: () => _deleteTask(task),
                      );
                    },
                    childCount: tasks.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaskFormScreen(userId: widget.user.uid),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(count.toString(),
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ]),
      ),
    );
  }
}