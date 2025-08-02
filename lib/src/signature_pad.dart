import 'package:flutter/material.dart';

import 'signature_controller.dart';
import 'signature_painter.dart';

/// A customizable signature pad widget
class SignaturePad extends StatefulWidget {
  /// Controller for managing signature state
  final SignatureController controller;

  /// Width of the signature pad
  final double? width;

  /// Height of the signature pad
  final double? height;

  /// Background color of the signature pad
  final Color backgroundColor;

  /// Border decoration for the signature pad
  final BoxDecoration? decoration;

  /// Callback when signature starts
  final VoidCallback? onSignatureStart;

  /// Callback when signature changes
  final VoidCallback? onSignatureChange;

  /// Callback when signature ends
  final VoidCallback? onSignatureEnd;

  const SignaturePad({
    super.key,
    required this.controller,
    this.width,
    this.height,
    this.backgroundColor = Colors.white,
    this.decoration,
    this.onSignatureStart,
    this.onSignatureChange,
    this.onSignatureEnd,
  });

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    super.dispose();
  }

  void _onControllerChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: widget.decoration ??
          BoxDecoration(
            color: widget.backgroundColor,
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
      child: ClipRRect(
        borderRadius: widget.decoration?.borderRadius as BorderRadius? ??
            BorderRadius.circular(8),
        child: GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: CustomPaint(
            painter: SignaturePainter(
              strokes: widget.controller.allStrokes,
              strokeColor: widget.controller.strokeColor,
              strokeWidth: widget.controller.strokeWidth,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }

  void _onPanStart(DragStartDetails details) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    
    widget.controller.startStroke(localPosition);
    widget.onSignatureStart?.call();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    
    widget.controller.addPoint(localPosition);
    widget.onSignatureChange?.call();
  }

  void _onPanEnd(DragEndDetails details) {
    widget.controller.endStroke();
    widget.onSignatureEnd?.call();
  }
}