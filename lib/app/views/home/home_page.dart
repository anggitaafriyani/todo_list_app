import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/task_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../widgets/task_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final taskC = Get.find<TaskController>();
  final authC = Get.find<AuthController>();

  late AnimationController _headerAnimC;
  late AnimationController _fabAnimC;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();

    _headerAnimC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fabAnimC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _headerFade = CurvedAnimation(parent: _headerAnimC, curve: Curves.easeOut);
    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _headerAnimC, curve: Curves.easeOutCubic),
        );

    _fabScale = CurvedAnimation(parent: _fabAnimC, curve: Curves.elasticOut);

    _headerAnimC.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _fabAnimC.forward();
    });
  }

  @override
  void dispose() {
    _headerAnimC.dispose();
    _fabAnimC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _getGreeting();
    final greetingEmoji = _getGreetingEmoji();

    final email = authC.user.value?.email ?? '';
    final name = email.contains('@') ? email.split('@')[0] : email;
    final displayName = name.isNotEmpty
        ? name[0].toUpperCase() + name.substring(1)
        : name;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Decorative background
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withOpacity(0.07),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -80,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accentBlue.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: _buildHeader(greeting, greetingEmoji, displayName),
                  ),
                ),

                _buildCategoryChips(),
                const SizedBox(height: 16),

                // Search
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSearchBar(),
                ),
                const SizedBox(height: 16),

                // Status filters (reactive inside)
                _buildFilterRow(),
                const SizedBox(height: 4),

                // Section title
                Obx(() => _buildSectionTitle()),

                Expanded(child: Obx(() {
                  taskC.filteredTasks.length; // Explicit read
                  return _buildTaskList();
                })),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: ScaleTransition(
        scale: _fabScale,
        child: _buildFAB(),
      ),
    );
  }

  Widget _buildHeader(String greeting, String emoji, String displayName) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      greeting,
                      style: GoogleFonts.dmSans(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [AppColors.goldLight, AppColors.gold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: Text(
                    displayName,
                    style: GoogleFonts.cormorantGaramond(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withOpacity(0.28),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.08),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _getDayName(),
                      style: GoogleFonts.dmSans(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMM yyyy').format(DateTime.now()),
                      style: GoogleFonts.dmSans(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => authC.logout(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.06)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppColors.textDim,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Keluar',
                        style: GoogleFonts.dmSans(
                          color: AppColors.textDim,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    const categories = <String>[
      'all',
      'Work',
      'Personal',
      'Wishlist',
      'Study',
      'Health',
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final label = categories[i];
          final filterValue = label == 'Semua' ? 'all' : label;
          final color = AppColors.categoryColors[label] ?? AppColors.gold;

          return Obx(() {
            final isSelected = taskC.filterCategory.value == filterValue;

            return GestureDetector(
            onTap: () {
              taskC.setCategoryFilter(filterValue);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.primaryGradient : null,
                color: isSelected ? null : AppColors.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.gold.withOpacity(0.6)
                      : Colors.white.withOpacity(0.07),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    label == 'All' ? Icons.apps_rounded : (AppColors.categoryIcons[label] ?? Icons.label),
                    size: 16,
                    color: isSelected ? AppColors.surface : color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.surface
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        onChanged: taskC.setSearch,
        style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
        decoration: InputDecoration(
          hintText: 'Cari tugas...',
          hintStyle: GoogleFonts.dmSans(
            color: AppColors.textDim,
            fontSize: 13.5,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: Icon(
              Icons.search_rounded,
              color: AppColors.textDim,
              size: 20,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Icon(
              Icons.tune_rounded,
              color: AppColors.gold.withOpacity(0.5),
              size: 18,
            ),
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 42),
          border: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppColors.gold.withOpacity(0.4),
              width: 1,
            ),
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    final filters = ['all', 'assigned', 'missing', 'done'];
    final filterLabels = <String, String>{
      'all': 'all',
      'assigned': 'Assigned',
      'missing': 'Missing',
      'done': 'Done',
    };

    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final f in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => taskC.setFilter(f),
                child: Obx(() {
                  final selected = taskC.filterStatus.value == f;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.primaryGradient : null,
                      color: selected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? AppColors.gold.withOpacity(0.6)
                            : Colors.white.withOpacity(0.07),
                        width: 1,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.gold.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [],
                    ),
                    child: Text(
                      filterLabels[f] ?? f,
                      style: GoogleFonts.dmSans(
                        color: selected
                            ? AppColors.surface
                            : AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                        letterSpacing: 0.2,
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    final count = taskC.filteredTasks.length;
    final filter = taskC.filterStatus.value;
    final labels = <String, String>{
      'all': 'Semua Tugas',
      'assigned': 'Tugas Assigned',
      'missing': 'Tugas Missing',
      'done': 'Tugas Selesai',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            labels[filter] ?? 'All',
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.25)),
            ),
            child: Text(
              '$count item',
              style: GoogleFonts.dmSans(
                color: AppColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    final tasks = taskC.filteredTasks.toList();
    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      itemCount: tasks.length,
      itemBuilder: (_, i) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 300 + (i * 60).clamp(0, 400)),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: child,
              ),
            );
          },
          child: TaskCard(task: tasks[i]),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.gold.withOpacity(0.15),
                  AppColors.gold.withOpacity(0.04),
                ],
              ),
              border: Border.all(
                color: AppColors.gold.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.inbox_outlined,
              size: 42,
              color: AppColors.gold.withOpacity(0.55),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum ada tugas',
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
              fontSize: 22,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap tombol + untuk menambah\ntugas pertamamu hari ini',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: AppColors.textDim,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.addTask),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: AppColors.surface, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Tambah Tugas',
                    style: GoogleFonts.dmSans(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.45),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.gold.withOpacity(0.15),
            blurRadius: 40,
            spreadRadius: 4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => Get.toNamed(AppRoutes.addTask),
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(
          Icons.add_rounded,
          color: AppColors.surface,
          size: 28,
        ),
      ),
    );
  }

  String _getDayName() {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[DateTime.now().weekday - 1];
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌤️';
    if (hour < 15) return '☀️';
    if (hour < 18) return '🌅';
    return '🌙';
  }
}
