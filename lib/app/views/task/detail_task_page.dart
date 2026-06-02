import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';

class DetailTaskPage extends StatelessWidget {
  const DetailTaskPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskModel task = Get.arguments as TaskModel;
    final taskC = Get.find<TaskController>();

    final Color priorityColor = task.priority == 'high'
        ? AppColors.priorityHigh
        : task.priority == 'medium'
        ? AppColors.priorityMedium
        : AppColors.priorityLow;

    final String deadlineText = DateFormat(
      'EEEE, dd MMMM yyyy',
      'id_ID',
    ).format(task.deadline);

    final String createdText = DateFormat(
      'dd MMMM yyyy HH:mm',
      'id_ID',
    ).format(task.createdAt);

    final String? reminderText = task.reminder == null
        ? null
        : DateFormat('dd MMMM yyyy HH:mm', 'id_ID').format(task.reminder!);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        elevation: 0,
        title: Text(
          'Detail Tugas',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primary),
            onPressed: () => Get.toNamed(AppRoutes.editTask, arguments: task),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: AppColors.priorityHigh),
            onPressed: () {
              Get.defaultDialog(
                title: 'Hapus Tugas',
                middleText: 'Yakin ingin menghapus tugas ini?',
                textConfirm: 'Hapus',
                textCancel: 'Batal',
                confirmTextColor: Colors.white,
                buttonColor: AppColors.priorityHigh,
                onConfirm: () {
                  taskC.deleteTask(task.id!);
                  Get.offAllNamed(AppRoutes.home);
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                _badge(
                  color: priorityColor,
                  text: task.priority == 'high'
                      ? 'Prioritas Tinggi'
                      : task.priority == 'medium'
                      ? 'Prioritas Sedang'
                      : 'Prioritas Rendah',
                ),
                const SizedBox(width: 8),
                _badge(
                  color: task.status == 'done'
                      ? AppColors.accentGreen
                      : task.status == 'missing'
                      ? AppColors.accentOrange
                      : AppColors.accentBlue,
                  text: task.status == 'done'
                      ? 'Selesai'
                      : task.status == 'missing'
                      ? 'Missing'
                      : 'Assigned',

                  secondary: true,
                ),
              ],
            ),

            const SizedBox(height: 24),

            _detailCard(
              icon: Icons.calendar_today_outlined,
              label: 'Deadline',
              value: deadlineText,
            ),
            const SizedBox(height: 12),

            _detailCard(
              icon: Icons.folder_outlined,
              label: 'Kategori',
              value: task.category,
            ),
            const SizedBox(height: 12),

            if (task.description.isNotEmpty) ...[
              _detailCard(
                icon: Icons.description_outlined,
                label: 'Deskripsi',
                value: task.description,
                multiline: true,
              ),
              const SizedBox(height: 12),
            ],

            if (reminderText != null) ...[
              _detailCard(
                icon: Icons.alarm_outlined,
                label: 'Reminder',
                value: reminderText,
              ),
              const SizedBox(height: 12),
            ],

            _detailCard(
              icon: Icons.access_time_outlined,
              label: 'Dibuat',
              value: createdText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge({
    required Color color,
    required String text,
    bool secondary = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: secondary ? color.withOpacity(0.12) : color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _detailCard({
    required IconData icon,
    required String label,
    required String value,
    bool multiline = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surface3, width: 1),
      ),
      child: Row(
        crossAxisAlignment: multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                  maxLines: multiline ? null : 1,
                  overflow: multiline
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
