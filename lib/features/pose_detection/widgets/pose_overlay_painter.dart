import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../../core/theme/app_theme.dart';
import '../models/pose_data.dart';
import '../utils/coordinates_translator.dart';

class PoseOverlayPainter extends CustomPainter {
  final PoseData poseData;
  final CameraLensDirection cameraLensDirection;

  PoseOverlayPainter({
    required this.poseData,
    required this.cameraLensDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final imageSize = Size(poseData.imageWidth, poseData.imageHeight);
    final rotation =
        InputImageRotation.values[poseData.rotation.clamp(0, 3)];

    final leftPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = PoseColors.leftSide;

    final rightPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = PoseColors.rightSide;

    final defaultPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = PoseColors.defaultPoint;

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = PoseColors.skeleton;

    for (final poseLandmarks in poseData.poses) {
      // Draw skeleton connections
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftHip, PoseLandmarkType.rightHip);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee);
      _drawLine(canvas, size, imageSize, rotation, poseLandmarks, linePaint,
          PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle);

      // Draw landmark points
      for (final entry in poseLandmarks.entries) {
        final point = entry.value;
        final landmark = PoseLandmarkType.values[point.type.clamp(0, 32)];

        final paint = _isLeftSide(landmark)
            ? leftPaint
            : _isRightSide(landmark)
                ? rightPaint
                : defaultPaint;

        final x = translateX(
          point.x,
          size,
          imageSize,
          rotation,
          cameraLensDirection,
        );
        final y = translateY(
          point.y,
          size,
          imageSize,
          rotation,
        );

        canvas.drawCircle(Offset(x, y), 6, paint);
      }
    }
  }

  void _drawLine(
    Canvas canvas,
    Size canvasSize,
    Size imageSize,
    InputImageRotation rotation,
    Map<int, dynamic> landmarks,
    Paint paint,
    PoseLandmarkType from,
    PoseLandmarkType to,
  ) {
    final fromPoint = landmarks[from.index];
    final toPoint = landmarks[to.index];
    if (fromPoint == null || toPoint == null) return;

    canvas.drawLine(
      Offset(
        translateX(fromPoint.x, canvasSize, imageSize, rotation,
            cameraLensDirection),
        translateY(fromPoint.y, canvasSize, imageSize, rotation),
      ),
      Offset(
        translateX(
            toPoint.x, canvasSize, imageSize, rotation, cameraLensDirection),
        translateY(toPoint.y, canvasSize, imageSize, rotation),
      ),
      paint,
    );
  }

  bool _isLeftSide(PoseLandmarkType type) {
    return type == PoseLandmarkType.leftShoulder ||
        type == PoseLandmarkType.leftElbow ||
        type == PoseLandmarkType.leftWrist ||
        type == PoseLandmarkType.leftHip ||
        type == PoseLandmarkType.leftKnee ||
        type == PoseLandmarkType.leftAnkle ||
        type == PoseLandmarkType.leftEye ||
        type == PoseLandmarkType.leftEar ||
        type == PoseLandmarkType.leftPinky ||
        type == PoseLandmarkType.leftIndex ||
        type == PoseLandmarkType.leftThumb ||
        type == PoseLandmarkType.leftHeel ||
        type == PoseLandmarkType.leftFootIndex;
  }

  bool _isRightSide(PoseLandmarkType type) {
    return type == PoseLandmarkType.rightShoulder ||
        type == PoseLandmarkType.rightElbow ||
        type == PoseLandmarkType.rightWrist ||
        type == PoseLandmarkType.rightHip ||
        type == PoseLandmarkType.rightKnee ||
        type == PoseLandmarkType.rightAnkle ||
        type == PoseLandmarkType.rightEye ||
        type == PoseLandmarkType.rightEar ||
        type == PoseLandmarkType.rightPinky ||
        type == PoseLandmarkType.rightIndex ||
        type == PoseLandmarkType.rightThumb ||
        type == PoseLandmarkType.rightHeel ||
        type == PoseLandmarkType.rightFootIndex;
  }

  @override
  bool shouldRepaint(covariant PoseOverlayPainter oldDelegate) {
    return oldDelegate.poseData != poseData;
  }
}
