import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';

import 'signature_controller.dart';
import 'signature_export_format.dart';

/// Utility class for signature operations
class SignatureUtils {
  /// Save signature to device storage
  static Future<String> saveSignature({
    required SignatureController controller,
    required SignatureExportFormat format,
    required double width,
    required double height,
    String? fileName,
    String? directoryPath,
  }) async {
    if (controller.isEmpty) {
      throw Exception('Cannot save empty signature');
    }

    // Generate filename if not provided
    fileName ??= 'signature_${DateTime.now().millisecondsSinceEpoch}';
    
    // Ensure filename has correct extension
    if (!fileName.endsWith('.${format.extension}')) {
      fileName = '$fileName.${format.extension}';
    }

    // Get bytes based on format
    Uint8List bytes;
    switch (format) {
      case SignatureExportFormat.png:
        bytes = await controller.toPngBytes(width: width, height: height);
        break;
      case SignatureExportFormat.jpg:
        bytes = await controller.toJpgBytes(width: width, height: height);
        break;
      case SignatureExportFormat.pdf:
        bytes = await controller.toPdfBytes(width: width, height: height);
        break;
    }

    // Get directory path
    Directory directory;
    if (directoryPath != null) {
      directory = Directory(directoryPath);
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    // Ensure directory exists
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    // Create file path
    final filePath = '${directory.path}/$fileName';
    
    // Write file
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    return filePath;
  }

  /// Get signature bytes in specified format
  static Future<Uint8List> getSignatureBytes({
    required SignatureController controller,
    required SignatureExportFormat format,
    required double width,
    required double height,
  }) async {
    if (controller.isEmpty) {
      throw Exception('Cannot export empty signature');
    }

    switch (format) {
      case SignatureExportFormat.png:
        return controller.toPngBytes(width: width, height: height);
      case SignatureExportFormat.jpg:
        return controller.toJpgBytes(width: width, height: height);
      case SignatureExportFormat.pdf:
        return controller.toPdfBytes(width: width, height: height);
    }
  }

  /// Validate signature dimensions
  static bool isValidDimensions(double width, double height) {
    return width > 0 && height > 0 && width <= 4096 && height <= 4096;
  }

  /// Get default signature pad size
  static Size getDefaultSize() {
    return const Size(300, 150);
  }

  /// Calculate aspect ratio
  static double calculateAspectRatio(double width, double height) {
    return width / height;
  }

  /// Get suggested file name with timestamp
  static String getSuggestedFileName(SignatureExportFormat format) {
    final timestamp = DateTime.now();
    final dateStr = '${timestamp.year}${timestamp.month.toString().padLeft(2, '0')}${timestamp.day.toString().padLeft(2, '0')}';
    final timeStr = '${timestamp.hour.toString().padLeft(2, '0')}${timestamp.minute.toString().padLeft(2, '0')}${timestamp.second.toString().padLeft(2, '0')}';
    return 'signature_${dateStr}_$timeStr.${format.extension}';
  }
}