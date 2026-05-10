// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../utils/app_strings.dart';
import '../widgets/task_card.dart';
import '../widgets/quote_card.dart';
import 'add_edit_task_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TaskProvider>();
      provider.startListening();
      provider.fetchQuote();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: const Text('Logout?'),
        content: const Text('You will be signed out of your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    context.read<TaskProvider>().stopListening();
    await context.read<AuthService>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openAddTask() {
    Navigator.of(context).push(
      _slideUpRoute(const AddEditTaskScreen()),
    );
  }

  void _openEditTask(TaskModel task) {
    Navigator.of(context).push(
      _slideUpRoute(AddEditTaskScreen(taskToEdit: task)),
    );
  }

  PageRoute _slideUpRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );
      },
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.goodMorning;
    if (hour < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => provider.fetchQuote(),
            child: CustomScrollView(
              slivers: [
                _buildAppBar(context, provider),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        // Quote card
                        const QuoteCard()
                            .animate()
                            .fadeIn(duration: 500.ms, delay: 200.ms)
                            .slideY(begin: 0.1, end: 0),
                        const SizedBox(height: AppSpacing.lg),
                        // Stats row
                        _buildStats(provider),
                        const SizedBox(height: AppSpacing.lg),
                        // Tab bar
                        _buildTabBar(context),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
                // Task list
                _buildTaskList(provider),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTask,
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'New Task',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ).animate(delay: 400.ms).scale(
            begin: const Offset(0, 0),
            end: const Offset(1, 1),
            curve: Curves.elasticOut,
            duration: 700.ms,
          ),
    );
  }

  Widget _buildAppBar(BuildContext context, TaskProvider provider) {
    final email = context.read<AuthService>().currentUserEmail ?? '';
    final name = email.split('@').first;

    return SliverAppBar(
      expandedHeight: 140,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, kToolbarHeight + 16, AppSpacing.lg, 0),
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_greeting,',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                        Text(
                          _capitalize(name) + ' 👋',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Avatar / logout
                  GestureDetector(
                    onTap: _logout,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty
                              ? name[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(TaskProvider provider) {
    return Row(
      children: [
        StatCard(
          label: 'Total',
          value: provider.totalCount,
          icon: Icons.list_alt_rounded,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.md),
        StatCard(
          label: 'Done',
          value: provider.completedCount,
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.completed,
        ),
        const SizedBox(width: AppSpacing.md),
        StatCard(
          label: 'Pending',
          value: provider.pendingCount,
          icon: Icons.pending_actions_rounded,
          color: AppColors.warning,
        ),
      ],
    ).animate(delay: 300.ms).fadeIn(duration: 500.ms);
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'Completed'),
        ],
        onTap: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildTaskList(TaskProvider provider) {
    final tasks = _tabController.index == 0
        ? provider.pendingTasks
        : provider.completedTasks;

    if (provider.isLoading) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    if (tasks.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(
          _tabController.index == 0
              ? 'No pending tasks! 🎉'
              : 'No completed tasks yet.',
          _tabController.index == 0
              ? 'Tap + to add your first task.'
              : 'Complete some tasks to see them here.',
          _tabController.index == 0
              ? Icons.add_task_rounded
              : Icons.task_alt_rounded,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final task = tasks[index];
            return TaskCard(
              task: task,
              index: index,
              onToggleComplete: () async {
                final error = await provider.toggleComplete(
                    task.id, !task.isCompleted);
                if (!mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error)),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(task.isCompleted
                          ? AppStrings.taskReopened
                          : AppStrings.taskCompleted),
                    ),
                  );
                }
              },
              onEdit: () => _openEditTask(task),
              onDelete: () async {
                final error = await provider.deleteTask(task.id);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text(error ?? AppStrings.taskDeleted),
                  ),
                );
              },
            );
          },
          childCount: tasks.length,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: AppColors.primary),
          ).animate().scale(
                begin: const Offset(0.5, 0.5),
                end: const Offset(1, 1),
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
          const SizedBox(height: AppSpacing.lg),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
