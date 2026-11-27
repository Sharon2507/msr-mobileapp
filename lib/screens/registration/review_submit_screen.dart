import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/registration_provider.dart';
import '../../widgets/custom_button.dart';
import 'registration_success_screen.dart';

class ReviewSubmitScreen extends StatelessWidget {
  const ReviewSubmitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RegistrationProvider>(context);

    final fields = {
      'Name': 'name',
      'Reporter ID': 'reporterId',
      'Mobile': 'mobile',
      'Email': 'email',
      'District': 'district',
      'Identity Type': 'identityType',
      'Identity Number': 'identityNumber',
      'Date of Birth': 'dob',
      'Address': 'address',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Review & Submit')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: Colors.red,
                size: 42,
              ),

              const SizedBox(height: 8),

              const Text(
                'Review & Submit',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const Text(
                'Step 5 of 5 • Final Verification',
                style: TextStyle(color: Colors.blueGrey),
              ),

              const SizedBox(height: 18),

              Expanded(
                child: Card(
                  color: Colors.white,
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      ...fields.entries.map((entry) {
                        return ListTile(
                          dense: true,
                          title: Text(
                            entry.key,
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            provider.data[entry.value] ?? 'Not provided',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      }),

                      const Divider(),

                      const Text(
                        'Face Registration',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      ListTile(
                        dense: true,
                        leading: Icon(
                          provider.facePhotoName == null
                              ? Icons.face_outlined
                              : Icons.check_circle,
                          color: provider.facePhotoName == null
                              ? Colors.orange
                              : Colors.green,
                        ),
                        title: const Text('Face Photo'),
                        subtitle: Text(
                          provider.facePhotoName ?? 'Not registered',
                        ),
                      ),

                      const Divider(),

                      const Text(
                        'Uploaded Documents',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      ...provider.documents.entries.map((entry) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text(entry.key.toUpperCase()),
                          subtitle: Text(entry.value),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: provider.confirmed,
                onChanged: (value) {
                  Provider.of<RegistrationProvider>(
                    context,
                    listen: false,
                  ).confirm(value ?? false);
                },
                title: const Text(
                  'I confirm that the above information is correct and valid.',
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: 8),

              CustomButton(
                text: 'Submit Registration',
                onPressed: () {
                  final currentProvider = Provider.of<RegistrationProvider>(
                    context,
                    listen: false,
                  );

                  if (!currentProvider.confirmed) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please confirm your information'),
                      ),
                    );
                    return;
                  }

                  if (currentProvider.facePhotoName == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please complete face registration'),
                      ),
                    );
                    return;
                  }

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegistrationSuccessScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
