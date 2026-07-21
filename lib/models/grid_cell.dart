import 'package:flutter/material.dart';
import '../core/constants.dart';

class GridCell {
  final bool filled;
  final Color? color;
  final PowerType power;
  final bool clearing;

  const GridCell({
    this.filled = false,
    this.color,
    this.power = PowerType.none,
    this.clearing = false,
  });

  static const empty = GridCell();

  GridCell copyWith({
    bool? filled,
    Color? color,
    PowerType? power,
    bool? clearing,
  }) {
    return GridCell(
      filled: filled ?? this.filled,
      color: color ?? this.color,
      power: power ?? this.power,
      clearing: clearing ?? this.clearing,
    );
  }
}
