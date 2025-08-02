import 'package:flutter/material.dart';
import 'package:flutter_signature/flutter_signature.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SignatureController Tests', () {
    late SignatureController controller;

    setUp(() {
      controller = SignatureController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('should initialize with empty signature', () {
      expect(controller.isEmpty, isTrue);
      expect(controller.isNotEmpty, isFalse);
      expect(controller.strokes, isEmpty);
    });

    test('should set stroke properties correctly', () {
      controller.setStrokeColor(Colors.red);
      controller.setStrokeWidth(5.0);
      controller.setBackgroundColor(Colors.blue);

      expect(controller.strokeColor, equals(Colors.red));
      expect(controller.strokeWidth, equals(5.0));
      expect(controller.backgroundColor, equals(Colors.blue));
    });

    test('should handle stroke operations', () {
      final point1 = const Offset(10, 10);
      final point2 = const Offset(20, 20);
      final point3 = const Offset(30, 30);

      // Start stroke
      controller.startStroke(point1);
      expect(controller.allStrokes.length, equals(1));

      // Add points
      controller.addPoint(point2);
      controller.addPoint(point3);
      expect(controller.allStrokes.first.length, equals(3));

      // End stroke
      controller.endStroke();
      expect(controller.strokes.length, equals(1));
      expect(controller.isNotEmpty, isTrue);
    });

    test('should clear all strokes', () {
      controller.startStroke(const Offset(10, 10));
      controller.addPoint(const Offset(20, 20));
      controller.endStroke();

      expect(controller.isNotEmpty, isTrue);
      
      controller.clear();
      
      expect(controller.isEmpty, isTrue);
      expect(controller.strokes, isEmpty);
    });

    test('should undo last stroke', () {
      // Add first stroke
      controller.startStroke(const Offset(10, 10));
      controller.endStroke();
      
      // Add second stroke
      controller.startStroke(const Offset(20, 20));
      controller.endStroke();

      expect(controller.strokes.length, equals(2));
      
      controller.undo();
      
      expect(controller.strokes.length, equals(1));
    });

    test('should handle undo on empty signature', () {
      expect(controller.isEmpty, isTrue);
      
      controller.undo(); // Should not throw
      
      expect(controller.isEmpty, isTrue);
    });
  });

  group('SignatureExportFormat Tests', () {
    test('should return correct extensions', () {
      expect(SignatureExportFormat.png.extension, equals('png'));
      expect(SignatureExportFormat.jpg.extension, equals('jpg'));
      expect(SignatureExportFormat.pdf.extension, equals('pdf'));
    });

    test('should return correct MIME types', () {
      expect(SignatureExportFormat.png.mimeType, equals('image/png'));
      expect(SignatureExportFormat.jpg.mimeType, equals('image/jpeg'));
      expect(SignatureExportFormat.pdf.mimeType, equals('application/pdf'));
    });

    test('should return correct display names', () {
      expect(SignatureExportFormat.png.displayName, equals('PNG Image'));
      expect(SignatureExportFormat.jpg.displayName, equals('JPEG Image'));
      expect(SignatureExportFormat.pdf.displayName, equals('PDF Document'));
    });
  });

  group('SignatureUtils Tests', () {
    test('should validate dimensions correctly', () {
      expect(SignatureUtils.isValidDimensions(300, 200), isTrue);
      expect(SignatureUtils.isValidDimensions(0, 200), isFalse);
      expect(SignatureUtils.isValidDimensions(300, 0), isFalse);
      expect(SignatureUtils.isValidDimensions(-10, 200), isFalse);
      expect(SignatureUtils.isValidDimensions(5000, 200), isFalse);
    });

    test('should return default size', () {
      final size = SignatureUtils.getDefaultSize();
      expect(size.width, equals(300));
      expect(size.height, equals(150));
    });

    test('should calculate aspect ratio correctly', () {
      expect(SignatureUtils.calculateAspectRatio(300, 150), equals(2.0));
      expect(SignatureUtils.calculateAspectRatio(400, 200), equals(2.0));
      expect(SignatureUtils.calculateAspectRatio(100, 200), equals(0.5));
    });

    test('should generate suggested file names with correct format', () {
      final pngName = SignatureUtils.getSuggestedFileName(SignatureExportFormat.png);
      final jpgName = SignatureUtils.getSuggestedFileName(SignatureExportFormat.jpg);
      final pdfName = SignatureUtils.getSuggestedFileName(SignatureExportFormat.pdf);

      expect(pngName.contains('signature_'), isTrue);
      expect(pngName.endsWith('.png'), isTrue);
      expect(jpgName.endsWith('.jpg'), isTrue);
      expect(pdfName.endsWith('.pdf'), isTrue);
    });
  });

  group('SignaturePainter Tests', () {
    test('should create painter with correct properties', () {
      final strokes = <List<Offset?>>[
        [const Offset(10, 10), const Offset(20, 20)]
      ];
      
      final painter = SignaturePainter(
        strokes: strokes,
        strokeColor: Colors.red,
        strokeWidth: 3.0,
      );

      expect(painter.strokes, equals(strokes));
      expect(painter.strokeColor, equals(Colors.red));
      expect(painter.strokeWidth, equals(3.0));
    });

    test('should determine repaint correctly', () {
      final strokes1 = <List<Offset?>>[
        [const Offset(10, 10), const Offset(20, 20)]
      ];
      final strokes2 = <List<Offset?>>[
        [const Offset(30, 30), const Offset(40, 40)]
      ];

      final painter1 = SignaturePainter(
        strokes: strokes1,
        strokeColor: Colors.red,
        strokeWidth: 3.0,
      );

      final painter2 = SignaturePainter(
        strokes: strokes2,
        strokeColor: Colors.red,
        strokeWidth: 3.0,
      );

      final painter3 = SignaturePainter(
        strokes: strokes1,
        strokeColor: Colors.blue,
        strokeWidth: 3.0,
      );

      // Different strokes should repaint
      expect(painter1.shouldRepaint(painter2), isTrue);
      
      // Different colors should repaint
      expect(painter1.shouldRepaint(painter3), isTrue);
      
      // Same properties should not repaint
      final painter4 = SignaturePainter(
        strokes: strokes1,
        strokeColor: Colors.red,
        strokeWidth: 3.0,
      );
      expect(painter1.shouldRepaint(painter4), isFalse);
    });
  });
}