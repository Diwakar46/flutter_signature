/// Export format options for signature
enum SignatureExportFormat {
  /// PNG format - lossless compression, supports transparency
  png,
  
  /// JPG format - lossy compression, smaller file size
  jpg,
  
  /// PDF format - vector-based, scalable
  pdf,
}

/// Extension methods for SignatureExportFormat
extension SignatureExportFormatExtension on SignatureExportFormat {
  /// Get file extension for the format
  String get extension {
    switch (this) {
      case SignatureExportFormat.png:
        return 'png';
      case SignatureExportFormat.jpg:
        return 'jpg';
      case SignatureExportFormat.pdf:
        return 'pdf';
    }
  }

  /// Get MIME type for the format
  String get mimeType {
    switch (this) {
      case SignatureExportFormat.png:
        return 'image/png';
      case SignatureExportFormat.jpg:
        return 'image/jpeg';
      case SignatureExportFormat.pdf:
        return 'application/pdf';
    }
  }

  /// Get human-readable name for the format
  String get displayName {
    switch (this) {
      case SignatureExportFormat.png:
        return 'PNG Image';
      case SignatureExportFormat.jpg:
        return 'JPEG Image';
      case SignatureExportFormat.pdf:
        return 'PDF Document';
    }
  }
}