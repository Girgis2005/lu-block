import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/block_shape.dart';
import '../models/grid_cell.dart';
import '../services/theme_service.dart';
import 'block_painter.dart';

class GameBoard extends StatelessWidget {
  final List<List<GridCell>> grid;
  final BlockShape? hoverShape;
  final int? hoverRow;
  final int? hoverCol;
  final bool hoverValid;
  final GameTheme theme;
  final Set<Offset> clearingCells;
  final double clearAnimValue;
  final List<int> previewRows;
  final List<int> previewCols;
  final double previewPulse;
  final List<Offset>? hintCells;
  final Color? hintColor;

  const GameBoard({
    super.key,
    required this.grid,
    required this.theme,
    this.hoverShape,
    this.hoverRow,
    this.hoverCol,
    this.hoverValid = true,
    this.clearingCells = const {},
    this.clearAnimValue = 0,
    this.previewRows = const [],
    this.previewCols = const [],
    this.previewPulse = 0,
    this.hintCells,
    this.hintColor,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _BoardPainter(
              grid: grid,
              theme: theme,
              hoverShape: hoverShape,
              hoverRow: hoverRow,
              hoverCol: hoverCol,
              hoverValid: hoverValid,
              clearingCells: clearingCells,
              clearAnimValue: clearAnimValue,
              previewRows: previewRows,
              previewCols: previewCols,
              previewPulse: previewPulse,
              hintCells: hintCells,
              hintColor: hintColor,
            ),
          );
        },
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final List<List<GridCell>> grid;
  final GameTheme theme;
  final BlockShape? hoverShape;
  final int? hoverRow;
  final int? hoverCol;
  final bool hoverValid;
  final Set<Offset> clearingCells;
  final double clearAnimValue;
  final List<int> previewRows;
  final List<int> previewCols;
  final double previewPulse;
  final List<Offset>? hintCells;
  final Color? hintColor;

  _BoardPainter({
    required this.grid,
    required this.theme,
    this.hoverShape,
    this.hoverRow,
    this.hoverCol,
    this.hoverValid = true,
    this.clearingCells = const {},
    this.clearAnimValue = 0,
    this.previewRows = const [],
    this.previewCols = const [],
    this.previewPulse = 0,
    this.hintCells,
    this.hintColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / GameConstants.gridSize;

    final bgRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final bgRRect = RRect.fromRectAndRadius(bgRect, const Radius.circular(16));
    final bgPaint = Paint()..color = theme.boardBg;
    canvas.drawRRect(bgRRect, bgPaint);

    for (var r = 0; r < GameConstants.gridSize; r++) {
      for (var c = 0; c < GameConstants.gridSize; c++) {
        final rect = Rect.fromLTWH(
          c * cellSize + 2,
          r * cellSize + 2,
          cellSize - 4,
          cellSize - 4,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
        canvas.drawRRect(rrect, Paint()..color = theme.emptyCell);
      }
    }

    if (previewRows.isNotEmpty || previewCols.isNotEmpty) {
      final glowAlpha = (0.25 + 0.35 * previewPulse).clamp(0.0, 1.0);
      final glowPaint = Paint()
        ..color = theme.accent.withValues(alpha: glowAlpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 4 * previewPulse);
      for (final r in previewRows) {
        final rect = Rect.fromLTWH(0, r * cellSize, size.width, cellSize);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          glowPaint,
        );
      }
      for (final c in previewCols) {
        final rect = Rect.fromLTWH(c * cellSize, 0, cellSize, size.height);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          glowPaint,
        );
      }
      final overlayPaint = Paint()
        ..color = theme.accent.withValues(alpha: 0.18 + 0.18 * previewPulse);
      for (final r in previewRows) {
        for (var c = 0; c < GameConstants.gridSize; c++) {
          final rect = Rect.fromLTWH(c * cellSize + 2, r * cellSize + 2, cellSize - 4, cellSize - 4);
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), overlayPaint);
        }
      }
      for (final c in previewCols) {
        for (var r = 0; r < GameConstants.gridSize; r++) {
          final rect = Rect.fromLTWH(c * cellSize + 2, r * cellSize + 2, cellSize - 4, cellSize - 4);
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), overlayPaint);
        }
      }
    }

    for (var r = 0; r < GameConstants.gridSize; r++) {
      for (var c = 0; c < GameConstants.gridSize; c++) {
        final cell = grid[r][c];
        if (!cell.filled) continue;
        final rect = Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize);
        final isClearing = clearingCells.contains(Offset(c.toDouble(), r.toDouble()));
        final scale = isClearing ? (1 - clearAnimValue) : 1.0;
        final glow = isClearing ? clearAnimValue : 0.0;
        if (scale > 0) {
          BlockPainter.paintBlock(
            canvas,
            rect,
            cell.color ?? theme.accent,
            power: cell.power,
            scale: scale,
            glow: glow,
          );
        }
      }
    }

    if (hintCells != null && hintCells!.isNotEmpty) {
      final color = hintColor ?? theme.accent;
      final paint = Paint()
        ..color = color.withValues(alpha: 0.55 + 0.30 * previewPulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      final fillPaint = Paint()
        ..color = color.withValues(alpha: 0.20 + 0.20 * previewPulse);
      for (final pos in hintCells!) {
        final rect = Rect.fromLTWH(
          pos.dx * cellSize + 3,
          pos.dy * cellSize + 3,
          cellSize - 6,
          cellSize - 6,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
        canvas.drawRRect(rrect, fillPaint);
        canvas.drawRRect(rrect, paint);
      }
    }

    if (hoverShape != null && hoverRow != null && hoverCol != null) {
      for (var r = 0; r < hoverShape!.rows; r++) {
        for (var c = 0; c < hoverShape!.cols; c++) {
          if (hoverShape!.cells[r][c] == 0) continue;
          final tr = hoverRow! + r;
          final tc = hoverCol! + c;
          if (tr < 0 || tr >= GameConstants.gridSize) continue;
          if (tc < 0 || tc >= GameConstants.gridSize) continue;
          final rect = Rect.fromLTWH(tc * cellSize, tr * cellSize, cellSize, cellSize);
          final color = hoverValid
              ? hoverShape!.color.withValues(alpha: 0.55)
              : Colors.red.withValues(alpha: 0.45);
          BlockPainter.paintBlock(canvas, rect, color, scale: 0.85);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) {
    return old.grid != grid ||
        old.hoverShape != hoverShape ||
        old.hoverRow != hoverRow ||
        old.hoverCol != hoverCol ||
        old.hoverValid != hoverValid ||
        old.clearingCells != clearingCells ||
        old.clearAnimValue != clearAnimValue ||
        old.previewRows != previewRows ||
        old.previewCols != previewCols ||
        old.previewPulse != previewPulse ||
        old.theme.id != theme.id;
  }
}
