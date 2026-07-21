import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/block_shape.dart';
import '../models/game_state.dart';
import '../models/grid_cell.dart';

class PlacementResult {
  final GameState state;
  final int linesCleared;
  final int gainedScore;
  final List<Offset> clearedCells;
  final bool triggeredFever;
  final List<PowerType> activatedPowers;
  final int starsThisMove;
  final int gemsThisMove;
  final int diamondsThisMove;

  PlacementResult({
    required this.state,
    required this.linesCleared,
    required this.gainedScore,
    required this.clearedCells,
    required this.triggeredFever,
    required this.activatedPowers,
    this.starsThisMove = 0,
    this.gemsThisMove = 0,
    this.diamondsThisMove = 0,
  });
}

class GameEngine {
  final Random _rng = Random();
  GameMode _spawnMode = GameMode.classic;

  void setSpawnMode(GameMode mode) {
    _spawnMode = mode;
  }

  BlockShape _randomShape() {
    if (_spawnMode == GameMode.levels) {
      return BlockShapes.random(
        _rng,
        powerChance: 0.02,
        starChance: 0.28,
        gemChance: 0.20,
        diamondChance: 0.15,
      );
    }
    return _randomShape();
  }

  bool canPlace(List<List<GridCell>> grid, BlockShape shape, int row, int col) {
    for (var r = 0; r < shape.rows; r++) {
      for (var c = 0; c < shape.cols; c++) {
        if (shape.cells[r][c] == 0) continue;
        final tr = row + r;
        final tc = col + c;
        if (tr < 0 || tr >= GameConstants.gridSize) return false;
        if (tc < 0 || tc >= GameConstants.gridSize) return false;
        if (grid[tr][tc].filled) return false;
      }
    }
    return true;
  }

  bool canPlaceAnywhere(List<List<GridCell>> grid, BlockShape shape) {
    for (var r = 0; r < GameConstants.gridSize; r++) {
      for (var c = 0; c < GameConstants.gridSize; c++) {
        if (canPlace(grid, shape, r, c)) return true;
      }
    }
    return false;
  }

  ({List<int> rows, List<int> cols}) previewLines(
    List<List<GridCell>> grid,
    BlockShape shape,
    int row,
    int col,
  ) {
    if (!canPlace(grid, shape, row, col)) return (rows: const [], cols: const []);
    final temp = placeShape(grid, shape, row, col);
    return findFullLines(temp);
  }

  ({int trayIndex, int row, int col})? bestMove(
    List<List<GridCell>> grid,
    List<BlockShape?> tray,
  ) {
    var bestScore = -1;
    int? bestIdx;
    int? bestRow;
    int? bestCol;
    for (var i = 0; i < tray.length; i++) {
      final s = tray[i];
      if (s == null) continue;
      for (var r = 0; r < GameConstants.gridSize; r++) {
        for (var c = 0; c < GameConstants.gridSize; c++) {
          if (!canPlace(grid, s, r, c)) continue;
          final next = placeShape(grid, s, r, c);
          final lines = findFullLines(next);
          var score = lines.rows.length * 100 + lines.cols.length * 100;
          score += s.cellCount * 5;
          for (var rr = 0; rr < s.rows; rr++) {
            for (var cc = 0; cc < s.cols; cc++) {
              if (s.cells[rr][cc] == 0) continue;
              final tr = r + rr;
              final tc = c + cc;
              var neighbors = 0;
              if (tr > 0 && next[tr - 1][tc].filled) neighbors++;
              if (tc > 0 && next[tr][tc - 1].filled) neighbors++;
              if (tr < GameConstants.gridSize - 1 && next[tr + 1][tc].filled) neighbors++;
              if (tc < GameConstants.gridSize - 1 && next[tr][tc + 1].filled) neighbors++;
              score += neighbors * 2;
            }
          }
          if (score > bestScore) {
            bestScore = score;
            bestIdx = i;
            bestRow = r;
            bestCol = c;
          }
        }
      }
    }
    if (bestIdx == null) return null;
    return (trayIndex: bestIdx, row: bestRow!, col: bestCol!);
  }

  List<List<GridCell>> placeShape(
    List<List<GridCell>> grid,
    BlockShape shape,
    int row,
    int col,
  ) {
    final newGrid = grid.map((r) => List<GridCell>.from(r)).toList();
    for (var r = 0; r < shape.rows; r++) {
      for (var c = 0; c < shape.cols; c++) {
        if (shape.cells[r][c] == 0) continue;
        final tr = row + r;
        final tc = col + c;
        final isAnchor = (r == 0 && c == 0) ||
            (r == shape.rows ~/ 2 && c == shape.cols ~/ 2);
        newGrid[tr][tc] = GridCell(
          filled: true,
          color: shape.color,
          power: isAnchor ? shape.power : PowerType.none,
        );
      }
    }
    return newGrid;
  }

  ({List<int> rows, List<int> cols}) findFullLines(List<List<GridCell>> grid) {
    final fullRows = <int>[];
    final fullCols = <int>[];
    for (var r = 0; r < GameConstants.gridSize; r++) {
      if (grid[r].every((cell) => cell.filled)) fullRows.add(r);
    }
    for (var c = 0; c < GameConstants.gridSize; c++) {
      var full = true;
      for (var r = 0; r < GameConstants.gridSize; r++) {
        if (!grid[r][c].filled) { full = false; break; }
      }
      if (full) fullCols.add(c);
    }
    return (rows: fullRows, cols: fullCols);
  }

  Set<Offset> activatePowers(List<List<GridCell>> grid, List<Offset> placedCells) {
    final cleared = <Offset>{};
    for (final pos in placedCells) {
      final r = pos.dy.toInt();
      final c = pos.dx.toInt();
      final cell = grid[r][c];
      if (cell.power == PowerType.none ||
          cell.power == PowerType.star ||
          cell.power == PowerType.gem ||
          cell.power == PowerType.diamond) {
        continue;
      }

      switch (cell.power) {
        case PowerType.bomb:
          for (var dr = -1; dr <= 1; dr++) {
            for (var dc = -1; dc <= 1; dc++) {
              final nr = r + dr;
              final nc = c + dc;
              if (nr >= 0 && nr < GameConstants.gridSize &&
                  nc >= 0 && nc < GameConstants.gridSize) {
                cleared.add(Offset(nc.toDouble(), nr.toDouble()));
              }
            }
          }
          break;
        case PowerType.lightning:
          for (var i = 0; i < GameConstants.gridSize; i++) {
            cleared.add(Offset(i.toDouble(), r.toDouble()));
            cleared.add(Offset(c.toDouble(), i.toDouble()));
          }
          break;
        case PowerType.rainbow:
          final target = cell.color;
          if (target != null) {
            for (var rr = 0; rr < GameConstants.gridSize; rr++) {
              for (var cc = 0; cc < GameConstants.gridSize; cc++) {
                if (grid[rr][cc].filled && grid[rr][cc].color == target) {
                  cleared.add(Offset(cc.toDouble(), rr.toDouble()));
                }
              }
            }
          }
          break;
        case PowerType.none:
        case PowerType.star:
        case PowerType.gem:
        case PowerType.diamond:
          break;
      }
    }
    return cleared;
  }

  PlacementResult applyPlacement(
    GameState state,
    BlockShape shape,
    int row,
    int col,
    int trayIndex,
  ) {
    var grid = placeShape(state.grid, shape, row, col);

    final placedCells = <Offset>[];
    for (var r = 0; r < shape.rows; r++) {
      for (var c = 0; c < shape.cols; c++) {
        if (shape.cells[r][c] == 1) {
          placedCells.add(Offset((col + c).toDouble(), (row + r).toDouble()));
        }
      }
    }

    final powerCleared = activatePowers(grid, placedCells);
    final activatedPowers = <PowerType>[];
    for (final p in placedCells) {
      final cell = grid[p.dy.toInt()][p.dx.toInt()];
      if (cell.power != PowerType.none) activatedPowers.add(cell.power);
    }

    final lines = findFullLines(grid);
    final clearedCells = <Offset>{...powerCleared};
    for (final r in lines.rows) {
      for (var c = 0; c < GameConstants.gridSize; c++) {
        clearedCells.add(Offset(c.toDouble(), r.toDouble()));
      }
    }
    for (final c in lines.cols) {
      for (var r = 0; r < GameConstants.gridSize; r++) {
        clearedCells.add(Offset(c.toDouble(), r.toDouble()));
      }
    }

    final newGrid = grid.map((r) => List<GridCell>.from(r)).toList();
    var starsThisMove = 0;
    var gemsThisMove = 0;
    var diamondsThisMove = 0;
    for (final pos in clearedCells) {
      final r = pos.dy.toInt();
      final c = pos.dx.toInt();
      final cell = newGrid[r][c];
      if (cell.power == PowerType.star) starsThisMove++;
      if (cell.power == PowerType.gem) gemsThisMove++;
      if (cell.power == PowerType.diamond) diamondsThisMove++;
      newGrid[r][c] = GridCell.empty;
    }

    final totalLines = lines.rows.length + lines.cols.length;
    final newCombo = totalLines > 0 ? state.combo + 1 : 0;
    final triggerFever = newCombo >= GameConstants.feverThreshold && !state.isFever;

    var gain = shape.cellCount * GameConstants.pointsPerCell;
    gain += totalLines * GameConstants.pointsPerLine;
    if (newCombo > 1) gain += newCombo * GameConstants.pointsPerCombo;
    gain += powerCleared.length * GameConstants.pointsPerCell;
    if (state.isFever || triggerFever) {
      gain = (gain * GameConstants.feverMultiplier).round();
    }

    final newTray = List<BlockShape?>.from(state.tray);
    newTray[trayIndex] = null;

    var refilled = newTray;
    if (newTray.every((s) => s == null)) {
      refilled = _generatePlayableTray(newGrid);
    }

    gain += starsThisMove * 75;
    gain += gemsThisMove * 150;
    gain += diamondsThisMove * 300;

    final newCoins = state.coins + (totalLines > 0 ? totalLines * 5 : 1) + gemsThisMove * 5 + diamondsThisMove * 15;
    final newScore = state.score + gain;
    final newHigh = newScore > state.highScore ? newScore : state.highScore;
    final newStars = state.starsCollected + starsThisMove;
    final newGems = state.gemsCollected + gemsThisMove;
    final newDiamonds = state.diamondsCollected + diamondsThisMove;

    final feverLeft = triggerFever
        ? GameConstants.feverDuration.inMilliseconds ~/ 16
        : (state.isFever ? state.feverFramesLeft : 0);

    final newState = state.copyWith(
      grid: newGrid,
      tray: refilled,
      score: newScore,
      highScore: newHigh,
      combo: newCombo,
      coins: newCoins,
      linesCleared: state.linesCleared + totalLines,
      isFever: triggerFever || state.isFever,
      feverFramesLeft: feverLeft,
      starsCollected: newStars,
      gemsCollected: newGems,
      diamondsCollected: newDiamonds,
    );

    final isOver = !_anyTrayPlaceable(newState);
    var won = state.mode == GameMode.starHunt && newStars >= 20;
    return PlacementResult(
      state: newState.copyWith(gameOver: isOver || won, victory: won),
      linesCleared: totalLines,
      gainedScore: gain,
      clearedCells: clearedCells.toList(),
      triggeredFever: triggerFever,
      activatedPowers: activatedPowers,
      starsThisMove: starsThisMove,
      gemsThisMove: gemsThisMove,
      diamondsThisMove: diamondsThisMove,
    );
  }

  bool _anyTrayPlaceable(GameState state) {
    for (final s in state.tray) {
      if (s == null) continue;
      if (canPlaceAnywhere(state.grid, s)) return true;
    }
    return state.tray.every((s) => s == null);
  }

  GameState refillTray(GameState state) {
    return state.copyWith(tray: _generatePlayableTray(state.grid));
  }

  List<BlockShape?> _generatePlayableTray(List<List<GridCell>> grid) {
    for (var attempt = 0; attempt < 10; attempt++) {
      final shapes = List<BlockShape?>.generate(
        GameConstants.trayCount,
        (_) => _randomShape(),
      );
      if (_traySolvable(grid, shapes)) return shapes;
    }
    return _generateFallbackTray(grid);
  }

  bool _traySolvable(List<List<GridCell>> grid, List<BlockShape?> tray) {
    for (final s in tray) {
      if (s == null) continue;
      if (!canPlaceAnywhere(grid, s)) return false;
    }
    return true;
  }

  List<BlockShape?> _generateFallbackTray(List<List<GridCell>> grid) {
    final tray = <BlockShape?>[];
    final smallShapes = [
      const [[1]],
      const [[1, 1]],
      const [[1], [1]],
    ];
    while (tray.length < GameConstants.trayCount) {
      final cells = smallShapes[_rng.nextInt(smallShapes.length)];
      tray.add(BlockShape(
        cells: cells,
        color: BlockColors.palette[_rng.nextInt(BlockColors.palette.length)],
      ));
    }
    return tray;
  }
}
