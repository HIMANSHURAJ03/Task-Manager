import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../bloc/task_bloc.dart';
import '../../core/app_routes.dart';
import '../../models/task.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;

  const TaskDetailsScreen({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bool completed = task.isCompleted;
    final bool overdue =
        !completed && task.dueDate.isBefore(DateTime.now());

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Task Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit task',
            onPressed: () {
              Navigator.pushReplacementNamed(
                context,
                AppRoutes.taskForm,
                arguments: task,
              );
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete task',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            8,
            20,
            30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TaskHeroCard(
                task: task,
                completed: completed,
                overdue: overdue,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _StatusCard(
                      completed: completed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PriorityCard(
                      priority: task.priority,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const _SectionTitle(
                icon: Icons.notes_outlined,
                title: 'Description',
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colorScheme.outline.withValues(
                      alpha: 0.12,
                    ),
                  ),
                ),
                child: Text(
                  task.description.isEmpty
                      ? 'No description provided for this task.'
                      : task.description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    color: task.description.isEmpty
                        ? colorScheme.onSurface.withValues(
                      alpha: 0.5,
                    )
                        : colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(
                icon: Icons.info_outline,
                title: 'Task Information',
              ),
              const SizedBox(height: 10),
              _InfoCard(
                children: [
                  _InfoRow(
                    icon: Icons.calendar_month_outlined,
                    iconColor:
                    overdue ? Colors.red : colorScheme.primary,
                    label: 'Due date',
                    value: DateFormat(
                      'EEEE, MMM d, yyyy',
                    ).format(task.dueDate),
                    valueColor: overdue ? Colors.red : null,
                  ),
                  const _Divider(),
                  _InfoRow(
                    icon: Icons.access_time_outlined,
                    iconColor: colorScheme.primary,
                    label: 'Due time',
                    value: DateFormat(
                      'hh:mm a',
                    ).format(task.dueDate),
                  ),
                  const _Divider(),
                  _InfoRow(
                    icon: Icons.add_circle_outline,
                    iconColor: colorScheme.primary,
                    label: 'Created',
                    value: DateFormat(
                      'MMM d, yyyy',
                    ).format(task.createdAt),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (task.isPendingSync) const _SyncBanner(),
              if (task.isPendingSync)
                const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.taskForm,
                          arguments: task,
                        );
                      },
                      icon: const Icon(
                        Icons.edit_outlined,
                      ),
                      label: const Text('Edit Task'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          52,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _confirmDelete(context),
                      icon: const Icon(
                        Icons.delete_outline,
                      ),
                      label: const Text('Delete'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          52,
                        ),
                        backgroundColor: colorScheme.error,
                        foregroundColor:
                        colorScheme.onError,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(16),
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

  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),
              SizedBox(width: 10),
              Text('Delete task?'),
            ],
          ),
          content: const Text(
            'This task will be permanently removed. '
                'This action cannot be undone.',
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                context.read<TaskBloc>().add(
                  DeleteTask(task),
                );

                Navigator.pop(dialogContext);
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.white,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Task deleted successfully',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(
                      seconds: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _TaskHeroCard extends StatelessWidget {
  final Task task;
  final bool completed;
  final bool overdue;

  const _TaskHeroCard({
    required this.task,
    required this.completed,
    required this.overdue,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final Color accentColor = completed
        ? Colors.green
        : overdue
        ? Colors.red
        : colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.18),
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius:
                  BorderRadius.circular(18),
                ),
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : Icons.task_alt_rounded,
                  color: accentColor,
                  size: 30,
                ),
              ),
              const Spacer(),
              _StatusBadge(
                completed: completed,
                overdue: overdue,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            task.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.2,
              decoration: completed
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 17,
                color: accentColor,
              ),
              const SizedBox(width: 7),
              Text(
                completed
                    ? 'Task completed'
                    : overdue
                    ? 'Overdue'
                    : 'Due ${DateFormat('MMM d').format(task.dueDate)}',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool completed;
  final bool overdue;

  const _StatusBadge({
    required this.completed,
    required this.overdue,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = completed
        ? Colors.green
        : overdue
        ? Colors.red
        : Colors.orange;

    final String label = completed
        ? 'Completed'
        : overdue
        ? 'Overdue'
        : 'Pending';

    final IconData icon = completed
        ? Icons.check_circle_outline
        : overdue
        ? Icons.warning_amber_rounded
        : Icons.schedule_outlined;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final bool completed;

  const _StatusCard({
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final color =
    completed ? Colors.green : Colors.orange;

    return _SmallInfoCard(
      icon: completed
          ? Icons.check_circle_outline
          : Icons.pending_actions,
      title: 'Status',
      value: completed ? 'Completed' : 'Pending',
      color: color,
    );
  }
}

class _PriorityCard extends StatelessWidget {
  final int priority;

  const _PriorityCard({
    required this.priority,
  });

  @override
  Widget build(BuildContext context) {
    final safePriority = priority.clamp(1, 3);

    const labels = [
      'Low',
      'Medium',
      'High',
    ];

    const colors = [
      Colors.green,
      Colors.orange,
      Colors.red,
    ];

    final color = colors[safePriority - 1];

    return _SmallInfoCard(
      icon: Icons.flag_outlined,
      title: 'Priority',
      value: labels[safePriority - 1],
      color: color,
    );
  }
}

class _SmallInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SmallInfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.dividerColor.withValues(
            alpha: 0.15,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme =
        Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.dividerColor.withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(
                alpha: 0.10,
              ),
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(
                      alpha: 0.55,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: Theme.of(context)
          .dividerColor
          .withValues(alpha: 0.10),
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(
          alpha: 0.10,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.orange.withValues(
            alpha: 0.20,
          ),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.cloud_upload_outlined,
            color: Colors.orange,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This task is waiting to be synchronized.',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}