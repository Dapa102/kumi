import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
    this.onDelete,
    this.onEdit,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  Color get _metaColor {
    if (task.isCompleted) return AppColors.muted;
    if (task.isOverdue) return AppColors.danger;
    if (task.isDueSoon) return AppColors.warning;
    return AppColors.muted;
  }

  String get _metaLabel {
    final time = DateFormat('HH.mm').format(task.dueTime);
    if (task.isCompleted) return time;
    if (task.isOverdue) return '$time · Terlambat';
    if (task.isDueSoon) return '$time · Segera';
    return time;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              _CheckButton(
                completed: task.isCompleted,
                onTap: onToggle,
                label: task.isCompleted
                    ? 'Tandai belum selesai'
                    : 'Tandai selesai',
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? AppColors.muted
                            : AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          task.isOverdue
                              ? Icons.error_outline_rounded
                              : Icons.schedule_rounded,
                          size: 13,
                          color: _metaColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _metaLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: _metaColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'Menu tugas',
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: AppColors.muted,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Hapus'),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.completed,
    required this.onTap,
    required this.label,
  });

  final bool completed;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: completed ? 'Belum selesai' : 'Selesai',
        child: Material(
          color: completed ? AppColors.accent : Colors.transparent,
          shape: CircleBorder(
            side: BorderSide(
              color: completed ? AppColors.accent : AppColors.outline,
              width: 1.5,
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(
                completed
                    ? Icons.check_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: completed ? Colors.white : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
