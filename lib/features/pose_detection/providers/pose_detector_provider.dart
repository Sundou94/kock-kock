import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/pose_detection_service.dart';

final poseDetectionServiceProvider = Provider<PoseDetectionService>((ref) {
  final service = PoseDetectionService();
  ref.onDispose(() => service.dispose());
  return service;
});
