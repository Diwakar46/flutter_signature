# Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-08-02

### Added
- Initial release of flutter_signature package
- `SignaturePad` widget for capturing signatures with touch input
- `SignatureController` for managing signature state and operations
- `SignaturePainter` custom painter for rendering signature strokes
- Export functionality for multiple formats:
  - PNG format (lossless compression with transparency support)
  - JPG format (lossy compression for smaller file sizes)
  - PDF format (vector-based, scalable documents)
- Customizable signature pad dimensions (width and height)
- Stroke customization options:
  - Stroke color configuration
  - Stroke width adjustment
  - Background color settings
- Signature editing capabilities:
  - Clear all strokes
  - Undo last stroke operation
- `SignatureUtils` utility class with helper methods:
  - Save signatures to device storage
  - Get signature bytes for network operations
  - Validate dimensions and generate filenames
- `SignatureExportFormat` enum for type-safe format selection
- Comprehensive example application demonstrating all features
- Full documentation with API reference and usage examples
- Support for all Flutter platforms (Android, iOS, Web, Windows, macOS, Linux)

### Features
- Smooth signature drawing with gesture detection
- Real-time signature rendering
- Memory-efficient stroke storage
- Customizable UI styling with BoxDecoration support
- Callback functions for signature events (start, change, end)
- Error handling for export operations
- Automatic file naming with timestamps
- Custom directory path support for file saving

### Dependencies
- `pdf: ^3.10.4` for PDF generation and export
- `path_provider: ^2.1.1` for accessing device file system

### Platform Requirements
- Flutter SDK: >=3.0.0
- Dart SDK: >=3.0.0
- Minimum platform versions as per Flutter framework requirements