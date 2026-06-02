import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_notifier.dart';
import '../widgets/custom_button.dart';

class EditTaskPage extends StatefulWidget {
  const EditTaskPage({super.key});

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late TextEditingController titleC;
  late TextEditingController descC;
  late DateTime deadline;
  late String priority;
  late TaskModel task;

  final taskC = Get.find<TaskController>();

  final List<String> priorities = ['low', 'medium', 'high'];

  @override
  void initState() {
    super.initState();
    task = Get.arguments as TaskModel;
    titleC = TextEditingController(text: task.title);
    descC = TextEditingController(text: task.description);
    deadline = task.deadline;
    priority = task.priority;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.gold,
            onPrimary: AppColors.surface,
            surface: AppColors.surface2,
            onSurface: AppColors.text,
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) setState(() => deadline = picked);
  }

  void _submit() {
    // Saat deadline berubah, status harus mengikuti aturan:
    // - done: tetap done
    // - belum done: deadline lewat => missing, selain itu => assigned
    if (task.status != 'done') {
      final derived = deadline.isBefore(DateTime.now())
          ? 'missing'
          : 'assigned';
      task = task.copyWith(status: derived);
    }

    if (titleC.text.isEmpty) {
      AppNotifier.showError('Error', 'Judul tidak boleh kosong');
      return;
    }

    taskC.updateTask(task.id!, {
      'title': titleC.text.trim(),
      'description': descC.text.trim(),
      'deadline': deadline,
      'priority': priority,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 20),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Edit Tugas',
                style: GoogleFonts.poppins(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Judul Tugas'),
                  const SizedBox(height: 8),
                  _darkTextField(
                    titleC,
                    'Masukkan judul tugas...',
                    Icons.title,
                  ),
                  const SizedBox(height: 20),

                  _sectionLabel('Deskripsi'),
                  const SizedBox(height: 8),
                  _darkTextField(
                    descC,
                    'Tambahkan deskripsi...',
                    Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),

                  _sectionLabel('Waktu'),
                  const SizedBox(height: 12),
                  _timePickerCard(
                    icon: Icons.calendar_today,
                    label: 'Deadline',
                    value: DateFormat('dd MMM yyyy').format(deadline),
                    onTap: _pickDate,
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 20),

                  _sectionLabel('Prioritas'),
                  const SizedBox(height: 12),
                  Row(
                    children: priorities.map((p) {
                      final isSelected = priority == p;
                      final color = p == 'high'
                          ? AppColors.priorityHigh
                          : p == 'medium'
                          ? AppColors.priorityMedium
                          : AppColors.priorityLow;
                      final label = p == 'high'
                          ? 'Tinggi'
                          : p == 'medium'
                          ? 'Sedang'
                          : 'Rendah';
                      final icon = p == 'high'
                          ? Icons.arrow_upward
                          : p == 'medium'
                          ? Icons.remove
                          : Icons.arrow_downward;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => priority = p),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsets.only(
                              right: p != 'high' ? 8 : 0,
                              left: p != 'low' ? 8 : 0,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.15)
                                  : AppColors.surface2,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : color.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(icon, color: color, size: 20),
                                const SizedBox(height: 4),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  Obx(
                    () => CustomButton(
                      text: taskC.isLoading.value
                          ? 'Menyimpan...'
                          : 'Update Tugas',
                      isLoading: taskC.isLoading.value,
                      icon: Icons.edit_note,
                      onPressed: taskC.isLoading.value ? null : _submit,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _darkTextField(
    TextEditingController c,
    String hint,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surface3, width: 1),
      ),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        style: GoogleFonts.poppins(fontSize: 14, color: AppColors.text),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: AppColors.textDim,
            fontSize: 13,
          ),
          prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.primary.withOpacity(0.3)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _timePickerCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surface3, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
