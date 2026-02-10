import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseDetectionService {
  final PoseDetector _poseDetector;
  bool _isBusy = false;

  PoseDetectionService()
      : _poseDetector = PoseDetector(options: PoseDetectorOptions());

  Future<List<Pose>> detectPoses(InputImage inputImage) async {
    if (_isBusy) return [];
    _isBusy = true;
    try {
      return await _poseDetector.processImage(inputImage);
    } finally {
      _isBusy = false;
    }
  }

  void dispose() {
    _poseDetector.close();
  }
}
