import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'kyc_details_screen.dart';

class BasicInfoScreen extends StatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final reporterIdController = TextEditingController();
  final districtController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    reporterIdController.dispose();
    districtController.dispose();
    super.dispose();
  }

  void continueToKyc() {
    if (!formKey.currentState!.validate()) return;

    final registration = context.read<RegistrationProvider>();
    registration.set('name', nameController.text.trim());
    // Keep this as frontend draft data; the API/database layer can persist it.
    registration.set('reporterId', reporterIdController.text.trim());
    registration.set('mobile', mobileController.text.trim());
    registration.set('email', emailController.text.trim());
    registration.set('district', districtController.text.trim());

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KycDetailsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reporter Registration')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const Icon(Icons.badge_outlined, color: AppColors.red, size: 42),
              const SizedBox(height: 8),
              const Text(
                'Reporter Registration',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Step 1 of 5 – Basic Information',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Form(
                  key: formKey,
                  child: ListView(
                    children: [
                      CustomTextField(
                        hint: 'Full name *',
                        icon: Icons.person_outline,
                        controller: nameController,
                        validator: (value) =>
                            Validators.required(value, 'Full name'),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hint: 'Mobile number *',
                        icon: Icons.phone_outlined,
                        controller: mobileController,
                        keyboardType: TextInputType.phone,
                        validator: Validators.mobile,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hint: 'Email address *',
                        icon: Icons.mail_outline,
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hint: 'Existing Reporter ID *',
                        icon: Icons.badge_outlined,
                        controller: reporterIdController,
                        validator: (value) =>
                            Validators.required(value, 'Reporter ID'),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        hint: 'District *',
                        icon: Icons.location_on_outlined,
                        controller: districtController,
                        validator: (value) =>
                            Validators.required(value, 'District'),
                      ),
                    ],
                  ),
                ),
              ),
              CustomButton(text: 'Next', onPressed: continueToKyc),
            ],
          ),
        ),
      ),
    );
  }
}
