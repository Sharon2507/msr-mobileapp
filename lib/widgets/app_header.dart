import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/localization.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/search/search_screen.dart';
import 'language_toggle.dart';

class AppHeader extends StatelessWidget {
  final String subtitle;
  final VoidCallback? onHome;
  final VoidCallback? onProfile;
  const AppHeader({super.key, this.subtitle = 'VIZIANAGARAM BUREAU', this.onHome, this.onProfile});

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.navy,
    padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
    child: Row(children: [
      InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onHome ?? () => Navigator.of(context).popUntil((route) => route.isFirst),
        child: Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(12)), alignment: Alignment.center, child: const Text('M', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))),
      ),
      const SizedBox(width: 9),
      Expanded(child: InkWell(onTap: onHome ?? () => Navigator.of(context).popUntil((route) => route.isFirst), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('MSR NEWS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(subtitle, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10))]))),
      IconButton(tooltip: context.tr('Search'), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())), icon: const Icon(Icons.search, color: Colors.white)),
      const LanguageToggle(),
      IconButton(tooltip: context.tr('Notifications'), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: const Icon(Icons.notifications_none, color: Colors.white)),
      IconButton(tooltip: context.tr('Profile'), onPressed: onProfile ?? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen(isReporter: true))), icon: const Icon(Icons.person_outline, color: Colors.white)),
    ]),
  );
}
