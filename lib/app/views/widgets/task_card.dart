import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  const TaskCard({super.key, required this.task});

  Color get _priorityColor {
    switch (task.priority) {
      case 'high':
        return AppColors.priorityHigh;
      case 'medium':
        return AppColors.priorityMedium;
      default:
        return AppColors.priorityLow;
    }
  }

  String get _priorityLabel {
    switch (task.priority) {
      case 'high':
        return 'Tinggi';
      case 'medium':
        return 'Sedang';
      default:
        return 'Rendah';
    }
  }

  bool get _isOverdue =>
      task.deadline.isBefore(DateTime.now()) && task.status == 'missing';

  @override
  Widget build(BuildContext context) {
    final taskC = Get.find<TaskController>();
    final isCompleted = task.status == 'done';

    final catColor =
        AppColors.categoryColors[task.category] ?? AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface3, width: 1),
        boxShadow: [
          BoxShadow(
            color: catColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left accent bar
              Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [catColor, catColor.withOpacity(0.4)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  child: Row(
                    children: [
                      // Checkbox
                      GestureDetector(
                        onTap: () => taskC.toggleStatus(task),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isCompleted
                                ? AppColors.buttonGradient
                                : null,
                            border: isCompleted
                                ? null
                                : Border.all(color: catColor, width: 2),

                            boxShadow: isCompleted
                                ? [
                                    BoxShadow(
                                      color: catColor.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: isCompleted
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Text content
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Get.toNamed(
                            AppRoutes.detailTask,
                            arguments: task,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Title
                              Text(
                                task.title,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: isCompleted
                                      ? AppColors.textDim
                                      : AppColors.text,
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (task.description.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  task.description,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 8),
                              // Tags row
                              Row(
                                children: [
                                  // Category chip
                                  _miniChip(
                                    AppColors.categoryIcons[task.category] ??
                                        Icons.label,
                                    task.category,
                                    catColor,
                                  ),
                                  const SizedBox(width: 6),
                                  // Priority chip
                                  _miniChip(
                                    Icons.flag_outlined,
                                    _priorityLabel,
                                    _priorityColor,
                                  ),
                                  const SizedBox(width: 6),
                                  // Reminder chip
                                  if (task.reminder != null)
                                    _miniChip(
                                      Icons.alarm,
                                      DateFormat(
                                        'HH:mm',
                                      ).format(task.reminder!),
                                      const Color(0xFF7B68BE),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Deadline
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 11,
                                    color: _isOverdue
                                        ? AppColors.priorityHigh
                                        : AppColors.textDim,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat(
                                      'dd MMM yyyy',
                                    ).format(task.deadline),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: _isOverdue
                                          ? AppColors.priorityHigh
                                          : AppColors.textMuted,
                                      fontWeight: _isOverdue
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  if (_isOverdue) ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '• Terlambat',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        color: AppColors.priorityHigh,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Menu button
                      PopupMenuButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.textDim,
                          size: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 8,
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Edit',
                                  style: GoogleFonts.poppins(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  color: AppColors.priorityHigh,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Hapus',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.priorityHigh,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (val) {
                          if (val == 'edit') {
                            Get.toNamed(AppRoutes.editTask, arguments: task);
                          } else {
                            Get.defaultDialog(
                              title: 'Hapus Tugas',
                              middleText:
                                  'Yakin ingin menghapus "${task.title}"?',
                              textConfirm: 'Hapus',
                              textCancel: 'Batal',
                              confirmTextColor: Colors.white,
                              buttonColor: AppColors.priorityHigh,
                              onConfirm: () {
                                taskC.deleteTask(task.id!);
                                Get.back();
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
