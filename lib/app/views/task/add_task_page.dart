import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_notifier.dart';
import '../widgets/custom_button.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final titleC = TextEditingController();
  final descC = TextEditingController();
  DateTime? deadline;
  DateTime? reminder;
  String priority = 'medium';
  String category = 'Personal';

  final taskC = Get.find<TaskController>();
  final authC = Get.find<AuthController>();

  final List<String> categories = [
    'Work',
    'Personal',
    'Wishlist',
    'Study',
    'Health',
  ];
  final List<String> priorities = ['low', 'medium', 'high'];

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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

  Future<void> _pickReminder() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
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
    if (pickedTime == null) return;

    setState(() {
      reminder = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _submit() {
    if (titleC.text.isEmpty || deadline == null) {
      AppNotifier.showError('Oops!', 'Judul dan deadline wajib diisi');
      return;
    }

    final task = TaskModel(
      title: titleC.text.trim(),
      description: descC.text.trim(),
      deadline: deadline!,
      priority: priority,
      status: 'assigned',

      category: category,
      reminder: reminder,
      createdAt: DateTime.now(),
      userId: authC.currentUserId,
    );

    taskC.addTask(task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── APP BAR ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Tugas Baru',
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

          // ── FORM ─────────────────────────────────────────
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

                  // Category
                  _sectionLabel('Kategori'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (_, i) {
                        final cat = categories[i];
                        final isSelected = category == cat;
                        final color =
                            AppColors.categoryColors[cat] ?? AppColors.gold;
                        return GestureDetector(
                          onTap: () => setState(() => category = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.15)
                                  : AppColors.surface2,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : color.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  AppColors.categoryIcons[cat],
                                  size: 16,
                                  color: color,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Priority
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
                  const SizedBox(height: 20),

                  // Deadline & Reminder
                  _sectionLabel('Waktu'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _timePickerCard(
                          icon: Icons.calendar_today,
                          label: 'Deadline',
                          value: deadline == null
                              ? 'Pilih tanggal'
                              : DateFormat('dd MMM yyyy').format(deadline!),
                          onTap: _pickDeadline,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timePickerCard(
                          icon: Icons.alarm,
                          label: 'Reminder',
                          value: reminder == null
                              ? 'Tidak ada'
                              : DateFormat('dd MMM, HH:mm').format(reminder!),
                          onTap: _pickReminder,
                          color: AppColors.accentPurple,
                          hasValue: reminder != null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Submit button
                  Obx(
                    () => CustomButton(
                      text: taskC.isLoading.value
                          ? 'Menyimpan...'
                          : 'Simpan Tugas',
                      isLoading: taskC.isLoading.value,
                      icon: Icons.add_task,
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
    bool hasValue = false,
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
                if (hasValue) ...[
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => reminder = null),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.accentRed,
                    ),
                  ),
                ],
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
