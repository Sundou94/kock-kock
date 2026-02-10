import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pose_detector_provider.dart';
import '../providers/pose_state_provider.dart';
import '../utils/input_image_converter.dart';
import '../widgets/pose_overlay_painter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  CameraDescription? _camera;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _camera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      _camera!,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.bgra8888,
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    await _cameraController!.startImageStream(_processImage);
    setState(() => _isInitialized = true);
  }

  void _processImage(CameraImage image) {
    if (_camera == null) return;

    final inputImage = cameraImageToInputImage(image, _camera!);
    if (inputImage == null) return;

    final service = ref.read(poseDetectionServiceProvider);
    service.detectPoses(inputImage).then((poses) {
      if (!mounted) return;
      ref.read(poseStateProvider.notifier).updatePoses(
            poses,
            image.width.toDouble(),
            image.height.toDouble(),
            _camera!.sensorOrientation ~/ 90,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final poseData = ref.watch(poseStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KockKock - Pose Detection'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isInitialized && _cameraController != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_cameraController!),
                if (poseData.poses.isNotEmpty)
                  CustomPaint(
                    painter: PoseOverlayPainter(
                      poseData: poseData,
                      cameraLensDirection:
                          _camera?.lensDirection ?? CameraLensDirection.front,
                    ),
                  ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
