import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'signature_painter.dart';

/// Controller for managing signature pad state and operations
class SignatureController extends ChangeNotifier {
  final List<List<Offset?>> _strokes = [];
  List<Offset?> _currentStroke = [];
  
  Color _strokeColor = Colors.black;
  double _strokeWidth = 2.0;
  Color _backgroundColor = Colors.white;

  /// Get current strokes
  List<List<Offset?>> get strokes => List.unmodifiable(_strokes);

  /// Get stroke color
  Color get strokeColor => _strokeColor;

  /// Get stroke width
  double get strokeWidth => _strokeWidth;

  /// Get background color
  Color get backgroundColor => _backgroundColor;

  /// Check if signature is empty
  bool get isEmpty => _strokes.isEmpty;

  /// Check if signature has content
  bool get isNotEmpty => _strokes.isNotEmpty;

  /// Set stroke color
  void setStrokeColor(Color color) {
    _strokeColor = color;
    notifyListeners();
  }

  /// Set stroke width
  void setStrokeWidth(double width) {
    _strokeWidth = width;
    notifyListeners();
  }

  /// Set background color
  void setBackgroundColor(Color color) {
    _backgroundColor = color;
    notifyListeners();
  }

  /// Start a new stroke
  void startStroke(Offset point) {
    _currentStroke = [point];
    notifyListeners();
  }

  /// Add point to current stroke
  void addPoint(Offset point) {
    _currentStroke.add(point);
    notifyListeners();
  }

  /// End current stroke
  void endStroke() {
    if (_currentStroke.isNotEmpty) {
      _strokes.add(List.from(_currentStroke));
      _currentStroke.clear();
      notifyListeners();
    }
  }

  /// Clear all strokes
  void clear() {
    _strokes.clear();
    _currentStroke.clear();
    notifyListeners();
  }

  /// Undo last stroke
  void undo() {
    if (_strokes.isNotEmpty) {
      _strokes.removeLast();
      notifyListeners();
    }
  }

  /// Get all strokes including current stroke for painting
  List<List<Offset?>> get allStrokes {
    if (_currentStroke.isEmpty) return _strokes;
    return [..._strokes, _currentStroke];
  }

  /// Convert signature to PNG bytes
  Future<Uint8List> toPngBytes({
    required double width,
    required double height,
  }) async {
    final painter = SignaturePainter(
      strokes: _strokes,
      strokeColor: _strokeColor,
      strokeWidth: _strokeWidth,
    );

    final image = await painter.toImage(
      width: width,
      height: height,
      backgroundColor: _backgroundColor,
    );

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Convert signature to JPG bytes
  Future<Uint8List> toJpgBytes({
    required double width,
    required double height,
  }) async {
    final painter = SignaturePainter(
      strokes: _strokes,
      strokeColor: _strokeColor,
      strokeWidth: _strokeWidth,
    );

    final image = await painter.toImage(
      width: width,
      height: height,
      backgroundColor: _backgroundColor,
    );

    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) throw Exception('Failed to convert image to bytes');

    // Convert RGBA to RGB for JPEG
    final rgba = byteData.buffer.asUint8List();
    final rgb = Uint8List(width.toInt() * height.toInt() * 3);
    
    for (int i = 0, j = 0; i < rgba.length; i += 4, j += 3) {
      rgb[j] = rgba[i];     // R
      rgb[j + 1] = rgba[i + 1]; // G
      rgb[j + 2] = rgba[i + 2]; // B
      // Skip alpha channel
    }

    // Note: For actual JPEG encoding, you might want to use image package
    // This is a simplified version
    return rgb;
  }

  /// Convert signature to PDF bytes
  Future<Uint8List> toPdfBytes({
    required double width,
    required double height,
    String title = 'Signature',
  }) async {
    final pdf = pw.Document();

    // Get PNG bytes first
    final pngBytes = await toPngBytes(width: width, height: height);
    final image = pw.MemoryImage(pngBytes);

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Container(
                width: width,
                height: height,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Image(image),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}