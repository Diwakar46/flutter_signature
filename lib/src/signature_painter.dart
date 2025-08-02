import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Custom painter for drawing signature strokes
class SignaturePainter extends CustomPainter {
  final List<List<Offset?>> strokes;
  final Color strokeColor;
  final double strokeWidth;

  SignaturePainter({
    required this.strokes,
    this.strokeColor = Colors.black,
    this.strokeWidth = 2.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      final path = Path();
      bool isFirst = true;

      for (final point in stroke) {
        if (point == null) {
          // End of stroke
          continue;
        }

        if (isFirst) {
          path.moveTo(point.dx, point.dy);
          isFirst = false;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SignaturePainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }

  /// Convert the painted signature to an image
  Future<ui.Image> toImage({
    required double width,
    required double height,
    Color backgroundColor = Colors.white,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    // Fill background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = backgroundColor,
    );

    // Draw signature
    paint(canvas, Size(width, height));

    final picture = recorder.endRecording();
    return await picture.toImage(width.toInt(), height.toInt());
  }
}