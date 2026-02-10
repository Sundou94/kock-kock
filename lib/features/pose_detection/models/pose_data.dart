import 'pose_landmark_point.dart';

class PoseData {
  final List<Map<int, PoseLandmarkPoint>> poses;
  final double imageWidth;
  final double imageHeight;
  final int rotation;

  const PoseData({
    required this.poses,
    required this.imageWidth,
    required this.imageHeight,
    required this.rotation,
  });

  static const PoseData empty = PoseData(
    poses: [],
    imageWidth: 0,
    imageHeight: 0,
    rotation: 0,
  );
}
