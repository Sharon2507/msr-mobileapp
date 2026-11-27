import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../providers/registration_provider.dart';
import '../../widgets/custom_button.dart';
import 'review_submit_screen.dart';

class UploadDocumentsScreen extends StatelessWidget {
  const UploadDocumentsScreen({super.key});

  Future<void> pickDocument(BuildContext context, String documentKey) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (file == null) {
        return;
      }

      final fileSize = await file.length();
      if (fileSize == null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to read selected file')),
        );
        return;
      }

      if (fileSize > 5 * 1024 * 1024) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Maximum file size is 5 MB')),
        );
        return;
      }

      await file.readAsBytes();

      if (!context.mounted) return;

      Provider.of<RegistrationProvider>(
        context,
        listen: false,
      ).setDocument(documentKey, file.name);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${file.name} selected successfully')),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('File selection failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final registration = Provider.of<RegistrationProvider>(context);

    final documents = registration.documents;

    return Scaffold(
      appBar: AppBar(title: const Text('Reporter Registration')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.upload_file, color: Colors.red, size: 42),
                    SizedBox(height: 8),
                    Text(
                      'Reporter Registration',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('Step 4 of 5 – Upload Documents'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Upload KYC Documents',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              _UploadTile(
                title: 'Aadhaar Card (Front)',
                description: 'Front side with photo',
                fileName: documents['front'],
                onTap: () => pickDocument(context, 'front'),
              ),

              _UploadTile(
                title: 'Aadhaar Card (Back)',
                description: 'Back side with address',
                fileName: documents['back'],
                onTap: () => pickDocument(context, 'back'),
              ),

              _UploadTile(
                title: 'Profile Photo (Clear Face)',
                description: 'Passport size portrait',
                fileName: documents['photo'],
                onTap: () => pickDocument(context, 'photo'),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  'Supported formats: JPG, PNG, PDF\n'
                  'Maximum size: 5 MB per file',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),

              const Spacer(),

              CustomButton(
                text: 'Next',
                onPressed: () {
                  final currentDocuments = Provider.of<RegistrationProvider>(
                    context,
                    listen: false,
                  ).documents;

                  final allUploaded =
                      currentDocuments.containsKey('front') &&
                      currentDocuments.containsKey('back') &&
                      currentDocuments.containsKey('photo');

                  if (!allUploaded) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please upload all three required documents',
                        ),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReviewSubmitScreen(),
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

class _UploadTile extends StatelessWidget {
  final String title;
  final String description;
  final String? fileName;
  final VoidCallback onTap;

  const _UploadTile({
    required this.title,
    required this.description,
    required this.fileName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final uploaded = fileName != null;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Icon(
          uploaded ? Icons.check_circle : Icons.badge_outlined,
          color: uploaded ? Colors.green : Colors.orange,
          size: 30,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          uploaded ? fileName! : description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: TextButton.icon(
          onPressed: onTap,
          icon: Icon(uploaded ? Icons.edit : Icons.upload),
          label: Text(uploaded ? 'Change' : 'Upload'),
        ),
      ),
    );
  }
}
