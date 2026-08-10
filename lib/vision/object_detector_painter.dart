import 'dart:io';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

import 'coordinates_translator.dart';

class ObjectDetectorPainter extends CustomPainter {
  ObjectDetectorPainter(
      this._objects,
      this.imageSize,
      this.rotation,
      this.cameraLensDirection,
      );

  final List<DetectedObject> _objects;
  final Size imageSize;
  final InputImageRotation rotation;
  final CameraLensDirection cameraLensDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = Colors.cyanAccent;

    final Paint background = Paint()..color = const Color(0xBB000000);

    for (final DetectedObject detectedObject in _objects) {
      final left = translateX(
        detectedObject.boundingBox.left,
        size,
        imageSize,
        rotation,
        cameraLensDirection,
      );
      final top = translateY(
        detectedObject.boundingBox.top,
        size,
        imageSize,
        rotation,
        cameraLensDirection,
      );
      final right = translateX(
        detectedObject.boundingBox.right,
        size,
        imageSize,
        rotation,
        cameraLensDirection,
      );
      final bottom = translateY(
        detectedObject.boundingBox.bottom,
        size,
        imageSize,
        rotation,
        cameraLensDirection,
      );

      final Rect rect = Rect.fromLTRB(left, top, right, bottom);

      final ParagraphBuilder builder = ParagraphBuilder(
        ParagraphStyle(
          textAlign: TextAlign.left,
          fontSize: 16,
          textDirection: TextDirection.ltr,
        ),
      );

      builder.pushStyle(ui.TextStyle(
          color: Colors.cyanAccent,
          fontWeight: FontWeight.bold,
          background: background));

      if (detectedObject.labels.isNotEmpty) {
        final label = detectedObject.labels
            .reduce((a, b) => a.confidence > b.confidence ? a : b);
        builder.addText('${label.text} ${(label.confidence * 100).toStringAsFixed(0)}%');
      }
      builder.pop();

      canvas.drawRect(rect, paint);

      final paragraph = builder.build();
      paragraph.layout(ParagraphConstraints(width: (right - left).abs()));

      canvas.drawParagraph(
        paragraph,
        Offset(
            Platform.isAndroid &&
                cameraLensDirection == CameraLensDirection.front
                ? right - paragraph.width
                : left,
            top - 20 < 0 ? top + 5 : top - 25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}