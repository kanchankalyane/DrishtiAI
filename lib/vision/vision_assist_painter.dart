import 'dart:io';
import 'dart:ui';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';

import 'coordinates_translator.dart';

class VisionAssistPainter extends CustomPainter {
  VisionAssistPainter(
      this.faces,
      this.objects,
      this.imageSize,
      this.rotation,
      this.cameraLensDirection,
      );

  final List<Face> faces;
  final List<DetectedObject> objects;
  final Size imageSize;
  final InputImageRotation rotation;
  final CameraLensDirection cameraLensDirection;

  @override
  void paint(Canvas canvas, Size size) {
    // Face Paint: Clean Red
    final Paint facePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.red;

    // Object Paint: Cyan
    final Paint objectPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.cyanAccent;

    final Paint background = Paint()..color = const Color(0xBB000000);

    // --- DRAW FACES ---
    for (final Face face in faces) {
      final rect = _translateRect(face.boundingBox, size);
      canvas.drawRect(rect, facePaint);
    }

    // --- DRAW OBJECTS ---
    for (final DetectedObject detectedObject in objects) {
      final rect = _translateRect(detectedObject.boundingBox, size);
      canvas.drawRect(rect, objectPaint);

      // Label for Objects (Useful for examiners/testers)
      if (detectedObject.labels.isNotEmpty) {
        final label = detectedObject.labels
            .reduce((a, b) => a.confidence > b.confidence ? a : b);

        const labelMap = {
          'Home goods': 'Furniture',
          'Fashion goods': 'Clothes',
          'Kitchenware': 'Utensil',
          'Electronic goods': 'Electronic Device',
          'Packaged goods': 'Package',
          'Place': 'Door',
          'Food': 'Food Item',
          'Plant': 'Plant',
        };

        String displayName = label.text;

        if (label.text.toLowerCase().contains("home")) {
          displayName = "Furniture";
        } else if (label.text.toLowerCase().contains("fashion")) {
          displayName = "Clothes";
        } else if (label.text.toLowerCase().contains("kitchen")) {
          displayName = "Utensil";
        } else if (label.text.toLowerCase().contains("electronic")) {
          displayName = "Electronic Device";
        } else if (label.text.toLowerCase().contains("place")) {
          displayName = "Door";
        } else if (label.text.toLowerCase().contains("food")) {
          displayName = "Food Item";
        } else if (label.text.toLowerCase().contains("plant")) {
          displayName = "Plant";
        }

        final builder = ParagraphBuilder(
          ParagraphStyle(
            textAlign: TextAlign.left,
            fontSize: 16,
            textDirection: TextDirection.ltr,
          ),
        )
          ..pushStyle(
            ui.TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
              background: background,
            ),
          )
          ..addText(' ${displayName.toUpperCase()} ');

        final paragraph = builder.build()..layout(ParagraphConstraints(width: rect.width));
        canvas.drawParagraph(paragraph, Offset(rect.left, rect.top - 25 < 0 ? rect.top + 5 : rect.top - 25));
      }
    }
  }

  /// Helper to translate ML Kit coordinates to Screen coordinates
  Rect _translateRect(Rect boundingBox, Size size) {
    final left = translateX(boundingBox.left, size, imageSize, rotation, cameraLensDirection);
    final top = translateY(boundingBox.top, size, imageSize, rotation, cameraLensDirection);
    final right = translateX(boundingBox.right, size, imageSize, rotation, cameraLensDirection);
    final bottom = translateY(boundingBox.bottom, size, imageSize, rotation, cameraLensDirection);

    return Rect.fromLTRB(
      Platform.isAndroid && cameraLensDirection == CameraLensDirection.front ? right : left,
      top,
      Platform.isAndroid && cameraLensDirection == CameraLensDirection.front ? left : right,
      bottom,
    );
  }

  @override
  bool shouldRepaint(covariant VisionAssistPainter oldDelegate) {
    return true;
  }
}