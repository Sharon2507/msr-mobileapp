import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/localization.dart';
import '../../core/utils/validators.dart';
import '../../mock_data/mock_reporter.dart';
import '../../models/report_model.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_text_field.dart';

class SubmitNewsScreen extends StatefulWidget {
  final String? reporterId;
  final String? reporterName;

  const SubmitNewsScreen({super.key, this.reporterId, this.reporterName});

  @override
  State<SubmitNewsScreen> createState() => _SubmitNewsScreenState();
}

class _SubmitNewsScreenState extends State<SubmitNewsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String? _category;
  Uint8List? _attachmentBytes;
  String _attachmentFileName = '';
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.image,
      );
      if (!mounted || file == null) return;

      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _attachmentBytes = bytes;
        _attachmentFileName = file.name;
      });
    } catch (_) {
      if (mounted) showMessage(context, 'Photo selection failed. Please try again.');
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      showMessage(context, 'Select a category');
      return;
    }

    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')} • '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
    final report = ReportModel(
      id: 'report-${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      location: _locationController.text.trim(),
      date: date,
      status: 'Pending',
      category: _category!.toUpperCase(),
      reporter: widget.reporterName?.trim().isNotEmpty == true
          ? widget.reporterName!.trim()
          : mockReporter.name,
      reporterId: widget.reporterId?.trim().isNotEmpty == true
          ? widget.reporterId!.trim()
          : mockReporter.id,
      storyDetails: _descriptionController.text.trim(),
      postedAt: now,
      expiresAt: now.add(const Duration(days: 30)),
      attachmentBytes: _attachmentBytes,
      attachmentFileName: _attachmentFileName,
    );
    _saveReport(report);
  }

  Future<void> _saveReport(ReportModel report) async {
    setState(() => _submitting = true);
    try {
      await context.read<ReportsProvider>().submit(report);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showMessage(context, 'Could not submit the story. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr('Submit News'))),
    body: Padding(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            Text(
              context.tr('File a New Story'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              hint: 'News Headline *',
              controller: _titleController,
              validator: (value) => Validators.required(value, 'Headline'),
            ),
            const SizedBox(height: 14),
            CustomDropdown(
              hint: 'Category *',
              items: const [
                'Politics',
                'Sports',
                'Cinema',
                'Business',
                'Education',
                'Agriculture',
                'Traffic',
                'Community',
              ],
              value: _category,
              onChanged: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              hint: 'Village / Mandal / District *',
              icon: Icons.location_on_outlined,
              controller: _locationController,
              validator: (value) => Validators.required(value, 'Location'),
            ),
            const SizedBox(height: 14),
            CustomTextField(
              hint: 'Story details *',
              controller: _descriptionController,
              maxLines: 6,
              validator: (value) => Validators.required(value, 'Story details'),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('Photo attachment (optional)'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _submitting ? null : _pickPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                _attachmentFileName.isEmpty
                    ? context.tr('Add a photo (optional)')
                    : context.tr('Change photo'),
              ),
            ),
            if (_attachmentBytes != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _attachmentBytes!,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
              TextButton.icon(
                onPressed: _submitting
                    ? null
                    : () => setState(() {
                        _attachmentBytes = null;
                        _attachmentFileName = '';
                      }),
                icon: const Icon(Icons.delete_outline),
                label: Text(context.tr('Remove photo')),
              ),
            ],
            const SizedBox(height: 20),
            CustomButton(
              text: 'Submit Story',
              busy: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    ),
  );
}
