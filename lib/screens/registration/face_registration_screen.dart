import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/custom_button.dart';
import 'upload_documents_screen.dart';

class FaceRegistrationScreen extends StatefulWidget {
  const FaceRegistrationScreen({super.key});

  @override
  State<FaceRegistrationScreen> createState() => _FaceRegistrationScreenState();
}

class _FaceRegistrationScreenState extends State<FaceRegistrationScreen> {
  CameraController? _cameraController;
  Uint8List? _photoBytes;
  bool _initializingCamera = true;
  bool _takingPhoto = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    _photoBytes = context.read<RegistrationProvider>().facePhotoBytes;
    if (_photoBytes == null) _initializeCamera();
    else _initializingCamera = false;
  }

  Future<void> _initializeCamera() async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', 'No camera was found on this device.');
      }

      CameraDescription selectedCamera = cameras.first;
      for (final camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.front) {
          selectedCamera = camera;
          break;
        }
      }

      controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _initializingCamera = false;
        _cameraError = null;
      });
    } on CameraException catch (error) {
      await controller?.dispose();
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError = error.code == 'CameraAccessDenied'
            ? 'Camera access was denied. Allow camera access and try again.'
            : 'Could not open the camera. Check camera access and try again.';
      });
    } catch (_) {
      await controller?.dispose();
      if (!mounted) return;
      setState(() {
        _initializingCamera = false;
        _cameraError = 'Could not open the camera. Check camera access and try again.';
      });
    }
  }

  Future<void> _captureFacePhoto() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _takingPhoto) {
      return;
    }

    setState(() => _takingPhoto = true);
    try {
      final photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();
      if (!mounted) return;

      if (bytes.length > 5 * 1024 * 1024) {
        setState(() => _takingPhoto = false);
        _showMessage('The captured photo is over 5 MB. Please retake it.');
        return;
      }

      await controller.dispose();
      if (!mounted) return;
      final fileName = 'reporter_face_${DateTime.now().millisecondsSinceEpoch}.jpg';
      context.read<RegistrationProvider>().registerFacePhoto(fileName, bytes);
      setState(() {
        _cameraController = null;
        _photoBytes = bytes;
        _takingPhoto = false;
      });
      _showMessage('Face photo captured for registration.');
    } on CameraException {
      if (!mounted) return;
      setState(() => _takingPhoto = false);
      _showMessage('Photo capture failed. Please try again.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _takingPhoto = false);
      _showMessage('Could not save the captured photo. Please try again.');
    }
  }

  Future<void> _retakePhoto() async {
    context.read<RegistrationProvider>().clearFacePhoto();
    setState(() {
      _photoBytes = null;
      _initializingCamera = true;
      _cameraError = null;
    });
    await _initializeCamera();
  }

  Future<void> _retryCamera() async {
    setState(() {
      _initializingCamera = true;
      _cameraError = null;
    });
    await _initializeCamera();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registration = context.watch<RegistrationProvider>();
    final controller = _cameraController;

    return Scaffold(
      appBar: AppBar(title: const Text('Reporter Registration')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Icon(Icons.face_retouching_natural, color: AppColors.red, size: 46),
                  const SizedBox(height: 8),
                  const Text(
                    'Face Registration',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Step 3 of 5 • Camera Capture',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Container(
                      width: 240,
                      height: 240,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _photoBytes == null ? AppColors.border : AppColors.green,
                          width: 3,
                        ),
                      ),
                      child: _photoBytes != null
                          ? Image.memory(_photoBytes!, fit: BoxFit.cover)
                          : _initializingCamera
                              ? const Center(child: CircularProgressIndicator())
                              : controller != null && controller.value.isInitialized
                                  ? CameraPreview(controller)
                                  : Icon(
                                      _cameraError == null ? Icons.person_outline : Icons.no_photography_outlined,
                                      color: AppColors.muted,
                                      size: 84,
                                    ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _cameraError ?? (_photoBytes == null
                        ? 'Position your face in the frame, then capture.'
                        : 'Photo captured: ${registration.facePhotoName}'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Use the front camera to capture a clear, recent photo. Photos from files or the gallery are not accepted.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _initializingCamera || _takingPhoto
                        ? null
                        : _photoBytes == null
                            ? _cameraError == null ? _captureFacePhoto : _retryCamera
                            : _retakePhoto,
                    icon: Icon(_photoBytes == null ? Icons.camera_alt_outlined : Icons.refresh),
                    label: Text(_photoBytes == null
                        ? _cameraError == null ? 'Capture Face Photo' : 'Retry Camera'
                        : 'Retake Photo'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: CustomButton(
                text: 'Next',
                onPressed: registration.facePhotoName == null
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const UploadDocumentsScreen(),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
