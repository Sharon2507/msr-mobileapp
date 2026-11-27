import 'package:flutter/material.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final c = TextEditingController();
  final f = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Forgot Password')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            'Enter your registered email or Reporter ID. We will guide you through account recovery.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          Form(
            key: f,
            child: CustomTextField(
              hint: 'Email or Reporter ID',
              controller: c,
              validator: (v) => Validators.required(v),
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            text: 'Continue',
            onPressed: () {
              if (f.currentState!.validate())
                showMessage(
                  context,
                  'Password recovery requires a connected backend.',
                );
            },
          ),
        ],
      ),
    ),
  );
}
