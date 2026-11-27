import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/registration_provider.dart';

/// Camera-only reporter profile photo editor.
class ProfilePhotoCaptureScreen extends StatefulWidget {
  const ProfilePhotoCaptureScreen({super.key});

  @override
  State<ProfilePhotoCaptureScreen> createState() =>
      _ProfilePhotoCaptureScreenState();
}

class _ProfilePhotoCaptureScreenState extends State<ProfilePhotoCaptureScreen> {
  CameraController? _camera;
  bool _loading = true;
  bool _capturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _openCamera();
  }

  Future<void> _openCamera() async {
    CameraController? camera;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('NoCamera', 'No camera found');
      final frontCameras = cameras.where(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );
      final controller = CameraController(
        frontCameras.isEmpty ? cameras.first : frontCameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      camera = controller;
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      await camera?.dispose();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Camera unavailable. Check camera permission and try again.';
      });
    }
  }

  Future<void> _capture() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final image = await camera.takePicture();
      final Uint8List bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 5 * 1024 * 1024) {
        setState(() => _capturing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo is over 5 MB. Please retake it.')),
        );
        return;
      }
      context.read<RegistrationProvider>().updateProfilePhoto(
        'reporter_profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
        bytes,
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo capture failed. Please try again.')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (!mounted || file == null) return;

      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo is over 5 MB. Choose a smaller image.')),
        );
        return;
      }

      context.read<RegistrationProvider>().updateProfilePhoto(file.name, bytes);
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load the selected photo. Please try again.')),
      );
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Update Profile Photo')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _camera != null && _camera!.value.isInitialized
                            ? CameraPreview(_camera!)
                            : Container(
                                color: AppColors.background,
                                alignment: Alignment.center,
                                child: Text(_error ?? 'Camera is not available.'),
                              ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loading || _capturing || _camera == null
                    ? null
                    : _capture,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_capturing ? 'Capturing…' : 'Capture new photo'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _capturing ? null : _pickFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose from gallery'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
