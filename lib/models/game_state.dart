import 'block_shape.dart';
import 'grid_cell.dart';
import '../core/constants.dart';

class GameState {
  final List<List<GridCell>> grid;
  final List<BlockShape?> tray;
  final int score;
  final int highScore;
  final int combo;
  final int feverFramesLeft;
  final bool isFever;
  final bool gameOver;
  final int coins;
  final int linesCleared;
  final int starsCollected;
  final int gemsCollected;
  final int diamondsCollected;
  final GameMode mode;
  final int? timeLeftMs;
  final bool victory;
  final int levelNumber;

  const GameState({
    required this.grid,
    required this.tray,
    this.score = 0,
    this.highScore = 0,
    this.combo = 0,
    this.feverFramesLeft = 0,
    this.isFever = false,
    this.gameOver = false,
    this.coins = 0,
    this.linesCleared = 0,
    this.starsCollected = 0,
    this.gemsCollected = 0,
    this.diamondsCollected = 0,
    this.mode = GameMode.classic,
    this.timeLeftMs,
    this.victory = false,
    this.levelNumber = 1,
  });

  factory GameState.initial({
    int highScore = 0,
    int coins = 0,
    GameMode mode = GameMode.classic,
  }) {
    final grid = List.generate(
      GameConstants.gridSize,
      (_) => List<GridCell>.filled(GameConstants.gridSize, GridCell.empty),
    );
    int? timeLeft;
    if (mode == GameMode.timeAttack) timeLeft = 90000;
    return GameState(
      grid: grid,
      tray: List.filled(GameConstants.trayCount, null),
      highScore: highScore,
      coins: coins,
      mode: mode,
      timeLeftMs: timeLeft,
    );
  }

  GameState copyWith({
    List<List<GridCell>>? grid,
    List<BlockShape?>? tray,
    int? score,
    int? highScore,
    int? combo,
    int? feverFramesLeft,
    bool? isFever,
    bool? gameOver,
    int? coins,
    int? linesCleared,
    int? starsCollected,
    int? gemsCollected,
    int? diamondsCollected,
    GameMode? mode,
    int? timeLeftMs,
    bool? victory,
    int? levelNumber,
  }) {
    return GameState(
      grid: grid ?? this.grid,
      tray: tray ?? this.tray,
      score: score ?? this.score,
      highScore: highScore ?? this.highScore,
      combo: combo ?? this.combo,
      feverFramesLeft: feverFramesLeft ?? this.feverFramesLeft,
      isFever: isFever ?? this.isFever,
      gameOver: gameOver ?? this.gameOver,
      coins: coins ?? this.coins,
      linesCleared: linesCleared ?? this.linesCleared,
      starsCollected: starsCollected ?? this.starsCollected,
      gemsCollected: gemsCollected ?? this.gemsCollected,
      diamondsCollected: diamondsCollected ?? this.diamondsCollected,
      mode: mode ?? this.mode,
      timeLeftMs: timeLeftMs ?? this.timeLeftMs,
      victory: victory ?? this.victory,
      levelNumber: levelNumber ?? this.levelNumber,
    );
  }
}
