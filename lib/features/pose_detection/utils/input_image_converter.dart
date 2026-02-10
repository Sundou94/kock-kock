import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

InputImage? cameraImageToInputImage(
  CameraImage image,
  CameraDescription camera,
) {
  final sensorOrientation = camera.sensorOrientation;
  final rotation = _rotationFromSensorOrientation(sensorOrientation);
  if (rotation == null) return null;

  final format = InputImageFormatValue.fromRawValue(image.format.raw);
  if (format == null) return null;

  return InputImage.fromBytes(
    bytes: image.planes.first.bytes,
    metadata: InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes.first.bytesPerRow,
    ),
  );
}

InputImageRotation? _rotationFromSensorOrientation(int sensorOrientation) {
  switch (sensorOrientation) {
    case 0:
      return InputImageRotation.rotation0deg;
    case 90:
      return InputImageRotation.rotation90deg;
    case 180:
      return InputImageRotation.rotation180deg;
    case 270:
      return InputImageRotation.rotation270deg;
    default:
      return null;
  }
}
