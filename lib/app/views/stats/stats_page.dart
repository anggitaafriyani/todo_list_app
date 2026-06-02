import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/task_controller.dart';

import '../../utils/app_colors.dart';

class StatsPage extends StatelessWidget {
  StatsPage({super.key});

  final taskC = Get.find<TaskController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'Statistik',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Obx(() {
            final allTasks = taskC.tasks;
            final total = allTasks.length;
            final doneCount = allTasks.where((t) => t.status == 'done').length;
            final assignedCount = allTasks
                .where((t) => t.status == 'assigned')
                .length;
            final missingCount = allTasks
                .where((t) => t.status == 'missing')
                .length;
            final activeCount = assignedCount + missingCount;

            // progress keseluruhan (global), sementara list tugas mengikuti filter kategori
            final percent = total == 0 ? 0.0 : doneCount / total;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Visualisasi progress',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),

                // Donut chart
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: Center(
                        child: _DonutProgress(
                          percent: percent,
                          colorDone: AppColors.accentGreen,
                          colorActive: AppColors.gold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _legendRow(
                            dotColor: AppColors.accentGreen,
                            label: 'Selesai',
                            value: '$doneCount',
                          ),
                          const SizedBox(height: 10),
                          _legendRow(
                            dotColor: AppColors.gold,
                            label: 'Aktif',
                            value: '$activeCount',
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.gold.withOpacity(0.22),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${(percent * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$doneCount dari $total tugas selesai',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _legendRow({
    required Color dotColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _DonutProgress extends StatelessWidget {
  final double percent; // 0..1
  final Color colorDone;
  final Color colorActive;

  const _DonutProgress({
    required this.percent,
    required this.colorDone,
    required this.colorActive,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DonutPainter(
        percent: percent.clamp(0.0, 1.0),
        colorDone: colorDone,
        colorActive: colorActive,
      ),
      child: const Center(child: _DonutLabel()),
    );
  }
}

class _DonutLabel extends StatelessWidget {
  const _DonutLabel();

  @override
  Widget build(BuildContext context) {
    // label diisi oleh painter background saja (tidak dependency), sehingga tidak perlu angka di sini.
    return const SizedBox.shrink();
  }
}

class _DonutPainter extends CustomPainter {
  final double percent;
  final Color colorDone;
  final Color colorActive;

  _DonutPainter({
    required this.percent,
    required this.colorDone,
    required this.colorActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - 10;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = colorActive.withOpacity(0.22);

    final donePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = colorDone;

    final startAngle = -3.141592653589793 / 2; // top
    final sweepAngle = 2 * 3.141592653589793 * percent;

    // base
    canvas.drawArc(rect, startAngle, 2 * 3.141592653589793, false, basePaint);
    // progress
    canvas.drawArc(rect, startAngle, sweepAngle, false, donePaint);

    // inner text
    final tp = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    final text = '${(percent * 100).toStringAsFixed(0)}%';
    tp.text = TextSpan(
      text: text,
      style: TextStyle(
        color: AppColors.textDark,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
    tp.layout();
    final textOffset = Offset(
      center.dx - tp.width / 2,
      center.dy - tp.height / 2,
    );
    tp.paint(canvas, textOffset);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.colorDone != colorDone ||
        oldDelegate.colorActive != colorActive;
  }
}
