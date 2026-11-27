import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/localization.dart';
import '../../screens/auth/reporter_login_screen.dart';
import '../../screens/auth/admin_login_screen.dart';
import '../../screens/main_shell/main_shell_screen.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  void _continue() {
    switch (_selectedRole) {
      // Keep the current user destination. Its dashboard is maintained by its owner.
      case 'User':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShellScreen()),
        );
        return;
      case 'Reporter':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReporterLoginScreen()),
        );
        return;
      case 'Admin':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
        );
        return;
      default:
        return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: LanguageToggle(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'M',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.appName,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            AppStrings.tagline,
                            style: TextStyle(
                              color: AppColors.navy,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  Text(
                    context.tr('Continue as'),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('Choose your account type to continue'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.navy,
                      ),
                      hintText: context.tr('Select account type'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.navy,
                          width: 1.5,
                        ),
                      ),
                    ),
                    items: ['User', 'Reporter', 'Admin']
                        .map(
                          (role) => DropdownMenuItem(
                            value: role,
                            child: Text(context.tr(role)),
                          ),
                        )
                        .toList(),
                    onChanged: (role) => setState(() => _selectedRole = role),
                  ),
                  const SizedBox(height: 18),
                  CustomButton(
                    text: 'Continue',
                    onPressed: _selectedRole == null ? null : _continue,
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.navy),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr(
                              'Reporters require ID verification & KYC approval',
                            ),
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 70,
                    child: CustomPaint(
                      painter: SkylinePainter(),
                      size: const Size(double.infinity, 70),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7DD6E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * .65)
      ..lineTo(size.width * .08, size.height * .65)
      ..lineTo(size.width * .08, size.height * .35)
      ..lineTo(size.width * .13, size.height * .35)
      ..lineTo(size.width * .13, size.height)
      ..lineTo(size.width * .2, size.height)
      ..lineTo(size.width * .2, size.height * .25)
      ..lineTo(size.width * .24, size.height * .25)
      ..lineTo(size.width * .24, size.height)
      ..lineTo(size.width * .34, size.height)
      ..lineTo(size.width * .34, size.height * .1)
      ..lineTo(size.width * .39, size.height * .1)
      ..lineTo(size.width * .44, size.height)
      ..lineTo(size.width, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
