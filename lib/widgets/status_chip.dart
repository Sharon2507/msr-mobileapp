import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/localization.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final approved = status.toLowerCase() == 'approved';
    final rejected = status.toLowerCase() == 'rejected';
    final color = approved ? AppColors.green : rejected ? AppColors.red : AppColors.amber;
    final background = approved ? AppColors.greenSoft : rejected ? AppColors.redSoft : AppColors.amberSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(context.tr(status), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
