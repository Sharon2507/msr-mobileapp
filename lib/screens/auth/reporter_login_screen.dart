import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/language_toggle.dart';
import '../main_shell/main_shell_screen.dart';
import 'forgot_password_screen.dart';
import '../registration/basic_info_screen.dart';
import '../../core/utils/localization.dart';

class ReporterLoginScreen extends StatefulWidget {
  const ReporterLoginScreen({super.key});
  @override
  State<ReporterLoginScreen> createState() => _ReporterLoginScreenState();
}

class _ReporterLoginScreenState extends State<ReporterLoginScreen> {
  final form = GlobalKey<FormState>();
  final id = TextEditingController();
  final pass = TextEditingController();
  bool hide = true;
  @override
  void dispose() {
    id.dispose();
    pass.dispose();
    super.dispose();
  }

  void login() {
    if (form.currentState!.validate()) {
      if (pass.text.length < 6) {
        showMessage(context, 'Password must contain at least 6 characters');
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainShellScreen(isReporter: true, reporterId: id.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Spacer(),
                const LanguageToggle(),
              ],
            ),
            const SizedBox(height: 28),
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: AppColors.redSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, color: AppColors.red, size: 38),
            ),
            const SizedBox(height: 18),
            Text(
              context.tr('Login as Reporter'),
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 55),
            Form(
              key: form,
              child: Column(
                children: [
                  CustomTextField(
                    hint: context.tr('Reporter ID *'),
                    icon: Icons.badge_outlined,
                    controller: id,
                    validator: (v) => Validators.required(v, 'Reporter ID'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    hint: context.tr('Password'),
                    icon: Icons.lock_outline,
                    controller: pass,
                    obscure: hide,
                    validator: Validators.password,
                    suffix: IconButton(
                      icon: Icon(
                        hide ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => hide = !hide),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordScreen(),
                        ),
                      ),
                      child: Text(
                        context.tr('Forgot Password?'),
                        style: TextStyle(color: AppColors.red),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(text: context.tr('Login'), onPressed: login),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.border)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'OR',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.border)),
                      ],
                    ),
                  ),
                  CustomButton(
                    text: context.tr('Continue with Google'),
                    outlined: true,
                    onPressed: () => showMessage(
                      context,
                      'Google sign-in needs Firebase configuration',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 75),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    "Don't have a reporter account?",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BasicInfoScreen()),
                  ),
                  child: Text(
                    context.tr('Register'),
                    style: TextStyle(color: AppColors.red),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
