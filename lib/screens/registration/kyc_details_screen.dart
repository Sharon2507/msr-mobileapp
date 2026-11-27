import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_dropdown.dart';
import 'face_registration_screen.dart';

class KycDetailsScreen extends StatefulWidget {
  const KycDetailsScreen({super.key});
  @override
  State<KycDetailsScreen> createState() => _KycDetailsScreenState();
}

class _KycDetailsScreenState extends State<KycDetailsScreen> {
  final f = GlobalKey<FormState>();
  final id = TextEditingController(),
      dob = TextEditingController(),
      address = TextEditingController();
  String type = 'Aadhaar Card';
  @override
  void dispose() {
    id.dispose();
    dob.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reporter Registration')),
    body: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const Icon(Icons.verified_user_outlined, color: Colors.red, size: 42),
          const Text(
            'Step 2 of 5 – KYC Details',
            style: TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 25),
          Expanded(
            child: Form(
              key: f,
              child: ListView(
                children: [
                  CustomDropdown(
                    hint: 'Identity Type',
                    items: const [
                      'Aadhaar Card',
                      'Voter ID',
                      'Driving Licence',
                      'Passport',
                    ],
                    value: type,
                    onChanged: (v) => setState(() => type = v!),
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    hint: 'Identity Number *',
                    icon: Icons.credit_card,
                    controller: id,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Identity number is required'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    hint: 'Date of Birth (DD/MM/YYYY) *',
                    icon: Icons.calendar_month,
                    controller: dob,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Date of birth is required'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    hint: 'Complete residential address *',
                    icon: Icons.location_on_outlined,
                    controller: address,
                    maxLines: 3,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Address is required'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          CustomButton(
            text: 'Next',
            onPressed: () {
              if (f.currentState!.validate()) {
                final p = context.read<RegistrationProvider>();
                p.set('identityType', type);
                p.set('identityNumber', id.text);
                p.set('dob', dob.text);
                p.set('address', address.text);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FaceRegistrationScreen(),
                  ),
                );
              }
            },
          ),
        ],
      ),
    ),
  );
}
