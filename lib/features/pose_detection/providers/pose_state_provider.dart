import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/pose_data.dart';
import '../models/pose_landmark_point.dart';

final poseStateProvider =
    StateNotifierProvider<PoseStateNotifier, PoseData>((ref) {
  return PoseStateNotifier();
});

class PoseStateNotifier extends StateNotifier<PoseData> {
  PoseStateNotifier() : super(PoseData.empty);

  void updatePoses(
    List<Pose> poses,
    double imageWidth,
    double imageHeight,
    int rotation,
  ) {
    final converted = poses.map((pose) {
      final landmarks = <int, PoseLandmarkPoint>{};
      for (final entry in pose.landmarks.entries) {
        landmarks[entry.key.index] = PoseLandmarkPoint(
          x: entry.value.x,
          y: entry.value.y,
          type: entry.key.index,
        );
      }
      return landmarks;
    }).toList();

    state = PoseData(
      poses: converted,
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      rotation: rotation,
    );
  }

  void clear() {
    state = PoseData.empty;
  }
}
