import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../bloc/task_bloc.dart';
import '../../models/task.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({
    super.key,
    this.task,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController descriptionController;

  late int priority;
  late DateTime dueDate;

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    final task = widget.task;

    titleController = TextEditingController(
      text: task?.title ?? '',
    );

    descriptionController = TextEditingController(
      text: task?.description ?? '',
    );

    priority = task?.priority ?? 2;

    dueDate = task?.dueDate ??
        DateTime.now().add(
          const Duration(days: 1),
        );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          isEditing ? 'Edit Task' : 'Create Task',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Form(
        key: formKey,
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
              _FormHeader(
                isEditing: isEditing,
              ),

              const SizedBox(height: 24),

              const _SectionTitle(
                icon: Icons.title_outlined,
                title: 'Task title',
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                decoration: _inputDecoration(
                  context,
                  hintText: 'What do you need to do?',
                  prefixIcon: Icons.task_alt_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task title is required';
                  }

                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              const _SectionTitle(
                icon: Icons.notes_outlined,
                title: 'Description',
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 5,
                maxLines: 8,
                maxLength: 500,
                decoration: _inputDecoration(
                  context,
                  hintText: 'Add some details about this task...',
                  prefixIcon: Icons.description_outlined,
                  alignLabelWithHint: true,
                ).copyWith(
                  contentPadding: const EdgeInsets.all(18),
                ),
              ),

              const SizedBox(height: 20),

              const _SectionTitle(
                icon: Icons.flag_outlined,
                title: 'Priority',
              ),

              const SizedBox(height: 10),

              _PrioritySelector(
                selectedPriority: priority,
                onChanged: (value) {
                  setState(() {
                    priority = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              const _SectionTitle(
                icon: Icons.calendar_month_outlined,
                title: 'Due date',
              ),

              const SizedBox(height: 10),

              _DateSelector(
                date: dueDate,
                onTap: _pickDate,
              ),

              const SizedBox(height: 28),

              _TaskSummaryCard(
                title: titleController.text.isEmpty
                    ? 'Your task'
                    : titleController.text.trim(),
                priority: priority,
                dueDate: dueDate,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(
                    isEditing
                        ? Icons.check_rounded
                        : Icons.add_task_rounded,
                  ),
                  label: Text(
                    isEditing
                        ? 'Save Changes'
                        : 'Create Task',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      double.infinity,
                      56,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      BuildContext context, {
        required String hintText,
        required IconData prefixIcon,
        bool alignLabelWithHint = false,
      }) {
    final theme = Theme.of(context);

    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(
        prefixIcon,
        size: 21,
      ),
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: theme.colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.15),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: theme.colorScheme.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: theme.colorScheme.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: theme.colorScheme.error,
          width: 1.5,
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(
        now.year - 1,
        now.month,
        now.day,
      ),
      lastDate: DateTime(
        now.year + 10,
        now.month,
        now.day,
      ),
      initialDate: dueDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) {
      return;
    }

    setState(() {
      dueDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        dueDate.hour,
        dueDate.minute,
      );
    });
  }

  void _submit() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final isNewTask = widget.task == null;

    context.read<TaskBloc>().add(
      SaveTask(
        existing: widget.task,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: priority,
        dueDate: dueDate,
      ),
    );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isNewTask
                    ? 'Task created successfully!'
                    : 'Task updated successfully!',
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class _FormHeader extends StatelessWidget {
  final bool isEditing;

  const _FormHeader({
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withValues(alpha: 0.16),
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              isEditing
                  ? Icons.edit_note_rounded
                  : Icons.add_task_rounded,
              size: 30,
              color: colorScheme.primary,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing
                      ? 'Update your task'
                      : 'Plan something great',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  isEditing
                      ? 'Make changes to your task details.'
                      : 'Add details and stay organized.',
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(
                      alpha: 0.55,
                    ),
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

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  final int selectedPriority;
  final ValueChanged<int> onChanged;

  const _PrioritySelector({
    required this.selectedPriority,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Low',
      'Medium',
      'High',
    ];

    const subtitles = [
      'Easy going',
      'Important',
      'Urgent',
    ];

    const colors = [
      Colors.green,
      Colors.orange,
      Colors.red,
    ];

    const icons = [
      Icons.keyboard_arrow_down_rounded,
      Icons.remove_rounded,
      Icons.keyboard_arrow_up_rounded,
    ];

    return Row(
      children: List.generate(
        3,
            (index) {
          final currentPriority = index + 1;
          final selected =
              selectedPriority == currentPriority;

          final color = colors[index];

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == 2 ? 0 : 8,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  onChanged(currentPriority);
                },
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 200,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.12)
                        : Theme.of(context)
                        .colorScheme
                        .surface,
                    borderRadius:
                    BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? color
                          : Theme.of(context)
                          .dividerColor
                          .withValues(alpha: 0.15),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icons[index],
                          color: color,
                          size: 20,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        labels[index],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected ? color : null,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        subtitles[index],
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateSelector({
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool overdue = date.isBefore(DateTime.now());

    final color = overdue
        ? Colors.red
        : colorScheme.primary;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: overdue
                  ? Colors.red.withValues(alpha: 0.3)
                  : colorScheme.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  color: color,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      overdue
                          ? 'Overdue date'
                          : 'Selected due date',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurface
                            .withValues(alpha: 0.5),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      DateFormat(
                        'EEEE, MMM d, yyyy',
                      ).format(date),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: overdue ? Colors.red : null,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colorScheme.onSurface.withValues(
                  alpha: 0.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskSummaryCard extends StatelessWidget {
  final String title;
  final int priority;
  final DateTime dueDate;

  const _TaskSummaryCard({
    required this.title,
    required this.priority,
    required this.dueDate,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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

    final safePriority = priority.clamp(1, 3);
    final priorityColor = colors[safePriority - 1];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Task preview',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.task_alt_rounded,
                  color: colorScheme.primary,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              _PreviewChip(
                icon: Icons.flag_outlined,
                text: labels[safePriority - 1],
                color: priorityColor,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _PreviewChip(
                  icon: Icons.calendar_today_outlined,
                  text: DateFormat(
                    'MMM d, yyyy',
                  ).format(dueDate),
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _PreviewChip({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}