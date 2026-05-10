import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../utils/app_theme.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final int index;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: [
        FadeEffect(duration: 300.ms, delay: (index * 60).ms),
        SlideEffect(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
          duration: 300.ms,
          delay: (index * 60).ms,
          curve: Curves.easeOut,
        ),
      ],
      child: Dismissible(
        key: Key(task.id),
        direction: DismissDirection.endToStart,
        background: _deleteBackground(),
        confirmDismiss: (_) async {
          HapticFeedback.mediumImpact();
          return await _confirmDelete(context);
        },
        onDismissed: (_) => onDelete(),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: task.isCompleted
                  ? AppColors.completed.withOpacity(0.3)
                  : task.isOverdue
                      ? AppColors.error.withOpacity(0.3)
                      : AppColors.border,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: task.isCompleted
                    ? AppColors.completed.withOpacity(0.08)
                    : AppColors.primary.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Checkbox
                    _CheckboxButton(
                      isCompleted: task.isCompleted,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onToggleComplete();
                      },
                    ),
                    const SizedBox(width: AppSpacing.md),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            task.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: task.isCompleted
                                      ? AppColors.textHint
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: task.isCompleted
                                        ? AppColors.textHint
                                        : AppColors.textSecondary,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          // Footer row
                          Row(
                            children: [
                              _DateChip(task: task),
                              const Spacer(),
                              _StatusBadge(task: task),
                              const SizedBox(width: AppSpacing.xs),
                              // Edit button
                              _IconActionButton(
                                icon: Icons.edit_rounded,
                                color: AppColors.primary.withOpacity(0.8),
                                onTap: onEdit,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              // Delete button
                              _IconActionButton(
                                icon: Icons.delete_outline_rounded,
                                color: AppColors.error.withOpacity(0.7),
                                onTap: () async {
                                  final confirmed = await _confirmDelete(context);
                                  if (confirmed) onDelete();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _deleteBackground() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.delete_rounded, color: Colors.white, size: 26),
          const SizedBox(height: 2),
          Text(
            'Delete',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl)),
            title: const Text('Delete task?'),
            content: const Text(
                'This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _CheckboxButton extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback onTap;

  const _CheckboxButton({required this.isCompleted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 250.ms,
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: isCompleted ? AppColors.completed : Colors.transparent,
          border: Border.all(
            color: isCompleted ? AppColors.completed : AppColors.textHint,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
            : null,
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final TaskModel task;
  const _DateChip({required this.task});

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    IconData chipIcon;

    if (task.isCompleted) {
      chipColor = AppColors.completed;
      chipIcon = Icons.check_circle_outline_rounded;
    } else if (task.isOverdue) {
      chipColor = AppColors.error;
      chipIcon = Icons.warning_amber_rounded;
    } else if (task.isDueToday) {
      chipColor = AppColors.warning;
      chipIcon = Icons.today_rounded;
    } else {
      chipColor = AppColors.textSecondary;
      chipIcon = Icons.calendar_today_rounded;
    }

    return Row(
      children: [
        Icon(chipIcon, size: 13, color: chipColor),
        const SizedBox(width: 4),
        Text(
          DateFormat('MMM d, h:mm a').format(task.dueDate),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: chipColor,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TaskModel task;
  const _StatusBadge({required this.task});

  @override
  Widget build(BuildContext context) {
    if (task.isCompleted) return const SizedBox.shrink();
    if (task.isOverdue) {
      return _badge('Overdue', AppColors.error.withOpacity(0.12), AppColors.error);
    }
    if (task.isDueToday) {
      return _badge('Today', AppColors.warning.withOpacity(0.12), AppColors.warning);
    }
    return const SizedBox.shrink();
  }

  Widget _badge(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _IconActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _IconActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

// Stat card for home dashboard
class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
