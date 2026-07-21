import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants.dart';

class BlockShape {
  final List<List<int>> cells;
  final Color color;
  final PowerType power;

  const BlockShape({
    required this.cells,
    required this.color,
    this.power = PowerType.none,
  });

  int get rows => cells.length;
  int get cols => cells.isEmpty ? 0 : cells[0].length;

  int get cellCount {
    var count = 0;
    for (final row in cells) {
      for (final c in row) {
        if (c == 1) count++;
      }
    }
    return count;
  }

  List<Offset> filledOffsets() {
    final result = <Offset>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (cells[r][c] == 1) result.add(Offset(c.toDouble(), r.toDouble()));
      }
    }
    return result;
  }
}

class BlockShapes {
  static final List<List<List<int>>> shapes = [
    [[1]],
    [[1, 1]],
    [[1], [1]],
    [[1, 1, 1]],
    [[1], [1], [1]],
    [[1, 1, 1, 1]],
    [[1], [1], [1], [1]],
    [[1, 1, 1, 1, 1]],
    [[1], [1], [1], [1], [1]],
    [[1, 1], [1, 1]],
    [[1, 1, 1], [1, 1, 1], [1, 1, 1]],
    [[1, 0], [1, 1]],
    [[0, 1], [1, 1]],
    [[1, 1], [1, 0]],
    [[1, 1], [0, 1]],
    [[1, 0, 0], [1, 0, 0], [1, 1, 1]],
    [[0, 0, 1], [0, 0, 1], [1, 1, 1]],
    [[1, 1, 1], [1, 0, 0], [1, 0, 0]],
    [[1, 1, 1], [0, 0, 1], [0, 0, 1]],
    [[1, 1, 0], [0, 1, 1]],
    [[0, 1, 1], [1, 1, 0]],
    [[1, 0], [1, 1], [0, 1]],
    [[0, 1], [1, 1], [1, 0]],
    [[1, 1, 1], [0, 1, 0]],
    [[0, 1, 0], [1, 1, 1]],
    [[1, 0], [1, 1], [1, 0]],
    [[0, 1], [1, 1], [0, 1]],
    [[1, 0, 1], [1, 1, 1]],
  ];

  static BlockShape random(
    Random rng, {
    double powerChance = 0.03,
    double starChance = 0.16,
    double gemChance = 0.10,
    double diamondChance = 0.06,
  }) {
    final shape = shapes[rng.nextInt(shapes.length)];
    final color = BlockColors.palette[rng.nextInt(BlockColors.palette.length)];
    PowerType power = PowerType.none;
    final roll = rng.nextDouble();
    if (roll < powerChance) {
      const powers = [PowerType.bomb, PowerType.lightning, PowerType.rainbow];
      power = powers[rng.nextInt(powers.length)];
    } else if (roll < powerChance + starChance) {
      power = PowerType.star;
    } else if (roll < powerChance + starChance + gemChance) {
      power = PowerType.gem;
    } else if (roll < powerChance + starChance + gemChance + diamondChance) {
      power = PowerType.diamond;
    }
    return BlockShape(cells: shape, color: color, power: power);
  }
}
