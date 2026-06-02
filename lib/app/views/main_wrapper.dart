import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home/home_page.dart';
import 'stats/stats_page.dart';
import 'profile/profile_page.dart';
import '../utils/app_colors.dart';

class MainWrapper extends StatelessWidget {
  MainWrapper({super.key});

  final RxInt currentIndex = 0.obs;

  final List<Widget> pages = [
    HomePage(),
    StatsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: pages[currentIndex.value],
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: currentIndex.value,
              onTap: (i) => currentIndex.value = i,
              backgroundColor: Colors.white,
              selectedItemColor: AppColors.primaryDark,
              unselectedItemColor: AppColors.textGrey,
              selectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.bold),
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart_outlined),
                  activeIcon: Icon(Icons.bar_chart),
                  label: 'Statistik',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ));
  }
}