import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/localization.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const BottomNavBar({super.key, required this.currentIndex, required this.onTap});

  static const items = [
    (Icons.home_outlined, 'Home'),
    (Icons.location_on_outlined, 'Local'),
    (Icons.newspaper_outlined, 'News'),
    (Icons.description_outlined, 'Reports'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
    currentIndex: currentIndex,
    onTap: onTap,
    type: BottomNavigationBarType.fixed,
    selectedItemColor: Colors.white,
    unselectedItemColor: Colors.white70,
    backgroundColor: AppColors.navy,
    elevation: 8,
    items: items.map((item) => BottomNavigationBarItem(icon: Icon(item.$1), label: context.tr(item.$2))).toList(),
  );
}
