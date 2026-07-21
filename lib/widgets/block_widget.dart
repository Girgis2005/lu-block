import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/block_shape.dart';
import 'block_painter.dart';

class BlockWidget extends StatelessWidget {
  final BlockShape shape;
  final double cellSize;
  final double opacity;

  const BlockWidget({
    super.key,
    required this.shape,
    required this.cellSize,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: shape.cols * cellSize,
        height: shape.rows * cellSize,
        child: CustomPaint(
          painter: _ShapePainter(shape: shape, cellSize: cellSize),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final BlockShape shape;
  final double cellSize;

  _ShapePainter({required this.shape, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    for (var r = 0; r < shape.rows; r++) {
      for (var c = 0; c < shape.cols; c++) {
        if (shape.cells[r][c] == 0) continue;
        final rect = Rect.fromLTWH(
          c * cellSize,
          r * cellSize,
          cellSize,
          cellSize,
        );
        final isAnchor = (r == 0 && c == 0) ||
            (r == shape.rows ~/ 2 && c == shape.cols ~/ 2);
        BlockPainter.paintBlock(
          canvas,
          rect,
          shape.color,
          power: isAnchor ? shape.power : PowerType.none,
          scale: 0.92,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter old) {
    return old.shape != shape || old.cellSize != cellSize;
  }
}
