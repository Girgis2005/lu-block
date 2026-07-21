import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../models/block_shape.dart';
import '../models/game_state.dart';
import '../models/grid_cell.dart';
import '../models/level.dart';
import '../services/achievements_service.dart';
import '../services/ads_service.dart';
import '../services/audio_service.dart';
import '../services/avatar_service.dart';
import '../services/game_engine.dart';
import '../services/lang_service.dart';
import '../services/level_service.dart';
import '../services/missions_service.dart';
import '../services/stats_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';
import '../widgets/treasure_chest_dialog.dart';
import 'tutorial_screen.dart';
import '../widgets/block_widget.dart';
import '../widgets/fake_ad_dialog.dart';
import '../widgets/game_board.dart';
import '../widgets/goals_strip.dart';
import '../widgets/lucy_character.dart' show LucyCharacter, LucyMood, AvatarType;
import '../widgets/particles.dart';
import '../widgets/score_panel.dart';

class GameScreen extends StatefulWidget {
  final ThemeService themeService;
  final LangService langService;
  final AudioService audioService;
  final MissionsService missionsService;
  final AdsService adsService;
  final StorageService storage;
  final GameMode mode;
  final LevelService? levelService;
  final int? levelNumber;
  final AchievementsService? achievementsService;
  final AvatarService? avatarService;
  final StatsService? statsService;

  const GameScreen({
    super.key,
    required this.themeService,
    required this.langService,
    required this.audioService,
    required this.missionsService,
    required this.adsService,
    required this.storage,
    this.mode = GameMode.classic,
    this.levelService,
    this.levelNumber,
    this.achievementsService,
    this.avatarService,
    this.statsService,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final GameEngine _engine = GameEngine();
  late GameState _state;
  GameState? _previousState;

  BlockShape? _draggingShape;
  int? _draggingTrayIndex;
  Offset? _pointerPosition;

  int? _hoverRow;
  int? _hoverCol;
  bool _hoverValid = false;

  Set<Offset> _clearingCells = {};
  List<Offset>? _hintCells;
  int? _hintTrayIndex;
  Color? _hintColor;
  Timer? _hintTimer;
  late AnimationController _clearAnim;
  late AnimationController _shakeAnim;
  late AnimationController _scoreFlash;
  late AnimationController _feverAnim;
  late AnimationController _previewPulse;
  List<int> _previewRows = const [];
  List<int> _previewCols = const [];

  final ParticleController _particles = ParticleController();
  final GlobalKey _boardKey = GlobalKey();

  String? _floatingMsg;
  Offset? _floatingMsgPos;
  late AnimationController _floatingMsgAnim;

  LucyMood _lucyMood = LucyMood.happy;
  String? _lucySpeech;
  final Random _rng = Random();

  Timer? _gameTimer;
  late DateTime _gameStartTime;
  int _maxComboThisGame = 0;
  int _blocksThisGame = 0;
  int _feversThisGame = 0;
  bool _statsRecorded = false;

  @override
  void initState() {
    super.initState();
    _gameStartTime = DateTime.now();
    _state = GameState.initial(mode: widget.mode);
    _loadInitial();
    _startTimerIfNeeded();
    _maybeShowTutorial();

    _clearAnim = AnimationController(vsync: this, duration: GameConstants.clearAnimDuration);
    _shakeAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _scoreFlash = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _floatingMsgAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _feverAnim = AnimationController(vsync: this, duration: const Duration(seconds: 10));
    _previewPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _feverAnim.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) setState(() => _state = _state.copyWith(isFever: false, feverFramesLeft: 0));
      }
    });
  }

  Level? _currentLevel;

  Future<void> _loadInitial() async {
    final hs = await widget.storage.getHighScore();
    final coins = await widget.storage.getCoins();
    _engine.setSpawnMode(widget.mode);
    setState(() {
      _state = GameState.initial(
        highScore: hs,
        coins: coins,
        mode: widget.mode,
      ).copyWith(levelNumber: widget.levelNumber ?? 1);
      _state = _engine.refillTray(_state);
      if (widget.mode == GameMode.levels && widget.levelNumber != null) {
        _currentLevel = Levels.get(widget.levelNumber!);
        _setLucy(LucyMood.happy, _lucyLine());
      }
    });
  }

  String? _lucyLine() {
    final lvl = _currentLevel;
    if (lvl == null) return null;
    return widget.langService.isArabic ? lvl.storyAr : lvl.storyEn;
  }

  bool _levelGoalsMet(GameState s) {
    final lvl = _currentLevel;
    if (lvl == null) return false;
    for (final g in lvl.goals) {
      switch (g.type) {
        case LevelGoalType.stars:
          if (s.starsCollected < g.target) return false;
          break;
        case LevelGoalType.gems:
          if (s.gemsCollected < g.target) return false;
          break;
        case LevelGoalType.diamonds:
          if (s.diamondsCollected < g.target) return false;
          break;
        case LevelGoalType.lines:
          if (s.linesCleared < g.target) return false;
          break;
        case LevelGoalType.score:
          if (s.score < g.target) return false;
          break;
      }
    }
    return true;
  }

  Future<void> _maybeShowTutorial() async {
    final seen = await TutorialScreen.hasSeen();
    if (seen || !mounted) return;
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => TutorialScreen(
        themeService: widget.themeService,
        langService: widget.langService,
        onDone: () => Navigator.pop(context),
      ),
    ));
  }

  void _startTimerIfNeeded() {
    if (widget.mode != GameMode.timeAttack) return;
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      if (_state.gameOver) {
        _gameTimer?.cancel();
        return;
      }
      final remaining = (_state.timeLeftMs ?? 0) - 100;
      if (remaining <= 0) {
        setState(() => _state = _state.copyWith(timeLeftMs: 0, gameOver: true));
        _gameTimer?.cancel();
        Future.delayed(const Duration(milliseconds: 400), _showGameOver);
      } else {
        setState(() => _state = _state.copyWith(timeLeftMs: remaining));
      }
    });
  }

  @override
  void dispose() {
    _clearAnim.dispose();
    _shakeAnim.dispose();
    _scoreFlash.dispose();
    _floatingMsgAnim.dispose();
    _feverAnim.dispose();
    _previewPulse.dispose();
    _gameTimer?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }

  Rect? _boardRect() {
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final pos = box.localToGlobal(Offset.zero);
    return Rect.fromLTWH(pos.dx, pos.dy, box.size.width, box.size.height);
  }

  void _onDragStart(int trayIndex, BlockShape shape, Offset globalPos) {
    setState(() {
      _draggingShape = shape;
      _draggingTrayIndex = trayIndex;
      _pointerPosition = globalPos;
      if (_hintTrayIndex != trayIndex) {
        _hintCells = null;
        _hintTrayIndex = null;
        _hintColor = null;
      }
      _updateHover();
    });
    widget.audioService.tap();
  }

  void _onDragUpdate(Offset globalPos) {
    setState(() {
      _pointerPosition = globalPos;
      _updateHover();
    });
  }

  static const double _liftCells = 1.8;

  Rect _ghostRect(BlockShape shape, double cellSize, Offset pointer) {
    final width = shape.cols * cellSize;
    final height = shape.rows * cellSize;
    final left = pointer.dx - width / 2;
    final top = pointer.dy - height - cellSize * _liftCells;
    return Rect.fromLTWH(left, top, width, height);
  }

  void _updateHover() {
    if (_draggingShape == null || _pointerPosition == null) {
      _hoverRow = null;
      _hoverCol = null;
      return;
    }
    final boardRect = _boardRect();
    if (boardRect == null) return;
    final cellSize = boardRect.width / GameConstants.gridSize;

    final shape = _draggingShape!;
    final ghost = _ghostRect(shape, cellSize, _pointerPosition!);

    final col = ((ghost.left - boardRect.left) / cellSize).round();
    final row = ((ghost.top - boardRect.top) / cellSize).round();

    _hoverRow = row;
    _hoverCol = col;
    _hoverValid = _engine.canPlace(_state.grid, shape, row, col);

    if (_hoverValid) {
      final preview = _engine.previewLines(_state.grid, shape, row, col);
      _previewRows = preview.rows;
      _previewCols = preview.cols;
    } else {
      _previewRows = const [];
      _previewCols = const [];
    }
  }

  void _onDragEnd() {
    if (_draggingShape != null && _hoverRow != null && _hoverCol != null && _hoverValid) {
      _placeBlock(_draggingShape!, _draggingTrayIndex!, _hoverRow!, _hoverCol!);
    }
    setState(() {
      _draggingShape = null;
      _draggingTrayIndex = null;
      _pointerPosition = null;
      _hoverRow = null;
      _hoverCol = null;
      _previewRows = const [];
      _previewCols = const [];
    });
  }

  Future<void> _placeBlock(BlockShape shape, int trayIndex, int row, int col) async {
    _previousState = _state;
    final result = _engine.applyPlacement(_state, shape, row, col, trayIndex);
    final preClearGrid = _engine.placeShape(_state.grid, shape, row, col);

    setState(() {
      _state = _state.copyWith(grid: preClearGrid);
      final newTray = List<BlockShape?>.from(_state.tray);
      newTray[trayIndex] = null;
      _state = _state.copyWith(tray: newTray);
      _clearingCells = result.clearedCells.toSet();
    });

    widget.audioService.place();
    widget.missionsService.trackEvent(MissionType.place, 1);
    _blocksThisGame++;
    if (result.state.combo > _maxComboThisGame) _maxComboThisGame = result.state.combo;
    if (result.triggeredFever) _feversThisGame++;

    if (result.linesCleared > 0 || result.clearedCells.isNotEmpty) {
      _emitClearParticles(result.clearedCells);
      widget.audioService.clearLine();
      widget.missionsService.trackEvent(MissionType.lines, result.linesCleared);
      if (result.activatedPowers.isNotEmpty) {
        widget.missionsService.trackEvent(MissionType.powers, result.activatedPowers.length);
      }

      _showFloatingMsg('+${result.gainedScore}', _hoverCenter());
      _shakeAnim.forward(from: 0);
      _clearAnim.forward(from: 0);
      await _clearAnim.forward(from: 0);
    }

    if (result.triggeredFever) {
      _feverAnim.forward(from: 0);
      widget.audioService.bigCombo();
      _setLucy(LucyMood.cheering, "FEVER!");
      _showFloatingMsg('FEVER!', _hoverCenter());
    } else if (result.starsThisMove > 0) {
      _setLucy(LucyMood.excited, '+${result.starsThisMove} ⭐');
      _showFloatingMsg('+${result.starsThisMove} ⭐', _hoverCenter());
    } else if (result.gemsThisMove > 0) {
      _setLucy(LucyMood.cheering, '+${result.gemsThisMove} 💎');
      _showFloatingMsg('+${result.gemsThisMove} 💎', _hoverCenter());
    } else if (result.linesCleared >= 2) {
      widget.audioService.bigCombo();
      _setLucy(LucyMood.excited, _comboMessage(result.linesCleared));
    } else if (result.linesCleared == 1) {
      _setLucy(LucyMood.happy, "Nice!");
    }

    setState(() {
      _state = result.state;
      _clearingCells = {};
      _hintCells = null;
      _hintTrayIndex = null;
      _hintColor = null;
    });

    widget.achievementsService?.increment(AchievementType.totalLines, result.linesCleared);
    widget.achievementsService?.increment(AchievementType.totalStars, result.starsThisMove);
    widget.achievementsService?.increment(AchievementType.totalGems, result.gemsThisMove);
    widget.achievementsService?.increment(AchievementType.totalDiamonds, result.diamondsThisMove);
    if (result.linesCleared >= 2) {
      widget.achievementsService?.increment(AchievementType.totalCombo, 1);
    }
    if (result.triggeredFever) {
      widget.achievementsService?.increment(AchievementType.fevers, 1);
    }
    widget.achievementsService?.setStat(AchievementType.totalScore, _state.score);
    if (widget.mode == GameMode.levels) {
      widget.achievementsService?.setStat(
        AchievementType.levelsBeaten,
        (widget.levelService?.highestUnlocked ?? 1) - 1,
      );
    }

    if (widget.mode == GameMode.levels && _currentLevel != null && _levelGoalsMet(_state)) {
      setState(() {
        _state = _state.copyWith(victory: true, gameOver: true);
      });
      await widget.levelService?.completeLevel(_currentLevel!.number);
      final reward = _currentLevel!.rewardCoins;
      await _addCoins(reward);
      widget.audioService.victory();
      _setLucy(LucyMood.cheering, "Victory! +$reward 🪙");
      _emitVictoryConfetti();
      Future.delayed(const Duration(milliseconds: 800), _showLevelComplete);
      return;
    }

    widget.missionsService.trackScore(_state.score);
    if (_state.score > _state.highScore) {
      await widget.storage.setHighScore(_state.score);
    }
    await widget.storage.setCoins(_state.coins);

    if (_state.gameOver) {
      _setLucy(LucyMood.worried, "Oh no...");
      Future.delayed(const Duration(milliseconds: 600), _showGameOver);
    } else if (!_anyPlaceable()) {
      _setLucy(LucyMood.worried, "Hmm, tight spot");
    }
  }

  String _comboMessage(int lines) {
    if (lines >= 4) return "AMAZING!";
    if (lines == 3) return "Triple!";
    return "Double!";
  }

  Offset _hoverCenter() {
    final rect = _boardRect();
    if (rect == null || _hoverRow == null || _hoverCol == null) {
      return rect?.center ?? Offset.zero;
    }
    final cellSize = rect.width / GameConstants.gridSize;
    return Offset(
      rect.left + (_hoverCol! + 0.5) * cellSize,
      rect.top + (_hoverRow! + 0.5) * cellSize,
    );
  }

  void _emitClearParticles(List<Offset> cells) {
    final rect = _boardRect();
    if (rect == null) return;
    final cellSize = rect.width / GameConstants.gridSize;
    for (final cell in cells) {
      final color = _state.grid[cell.dy.toInt()][cell.dx.toInt()].color ?? widget.themeService.current.accent;
      final origin = Offset(
        rect.left + (cell.dx + 0.5) * cellSize,
        rect.top + (cell.dy + 0.5) * cellSize,
      );
      _particles.emitBurst(origin, color, count: 12, speed: 200);
    }
  }

  void _showFloatingMsg(String msg, Offset pos) {
    setState(() {
      _floatingMsg = msg;
      _floatingMsgPos = pos;
    });
    _floatingMsgAnim.forward(from: 0);
  }

  void _setLucy(LucyMood mood, String? speech) {
    setState(() {
      _lucyMood = mood;
      _lucySpeech = speech;
    });
    if (speech != null) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _lucySpeech = null);
      });
    }
  }

  bool _anyPlaceable() {
    for (final s in _state.tray) {
      if (s == null) continue;
      if (_engine.canPlaceAnywhere(_state.grid, s)) return true;
    }
    return _state.tray.every((s) => s == null);
  }

  Future<void> _showHint() async {
    if (_state.coins < 50) {
      final ok = await showFakeRewardedAd(context, reward: AdReward.shuffle, lang: widget.langService);
      if (!ok) return;
    } else {
      setState(() => _state = _state.copyWith(coins: _state.coins - 50));
      await widget.storage.setCoins(_state.coins);
    }
    final best = _engine.bestMove(_state.grid, _state.tray);
    if (best == null) return;
    final shape = _state.tray[best.trayIndex]!;
    final cells = <Offset>[];
    for (var r = 0; r < shape.rows; r++) {
      for (var c = 0; c < shape.cols; c++) {
        if (shape.cells[r][c] == 1) {
          cells.add(Offset((best.col + c).toDouble(), (best.row + r).toDouble()));
        }
      }
    }
    setState(() {
      _hintCells = cells;
      _hintTrayIndex = best.trayIndex;
      _hintColor = shape.color;
    });
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _hintCells = null;
          _hintTrayIndex = null;
          _hintColor = null;
        });
      }
    });
  }

  Future<void> _undo() async {
    if (_previousState == null) return;
    setState(() {
      _state = _previousState!;
      _previousState = null;
    });
    widget.audioService.tap();
  }

  Future<void> _watchAdForReward(AdReward reward) async {
    final ok = await showFakeRewardedAd(
      context,
      reward: reward,
      lang: widget.langService,
    );
    if (!ok) return;
    switch (reward) {
      case AdReward.continueGame:
        _resurrectGame();
        break;
      case AdReward.undo:
        await _undo();
        break;
      case AdReward.coins50:
        await _addCoins(50);
        break;
      case AdReward.coins100:
        await _addCoins(100);
        break;
      case AdReward.shuffle:
      case AdReward.extraTrayRefresh:
        setState(() => _state = _engine.refillTray(_state));
        break;
      case AdReward.bombPowerup:
      case AdReward.lightningPowerup:
      case AdReward.rainbowPowerup:
        _injectPowerBlock(reward);
        break;
      case AdReward.doubleCoins:
        await _addCoins(_state.coins);
        break;
    }
  }

  Future<void> _addCoins(int amount) async {
    setState(() => _state = _state.copyWith(coins: _state.coins + amount));
    await widget.storage.setCoins(_state.coins);
  }

  void _resurrectGame() {
    final newGrid = _state.grid.map((r) => List<GridCell>.from(r)).toList();
    final rng = Random();
    for (var i = 0; i < 12; i++) {
      final r = rng.nextInt(GameConstants.gridSize);
      final c = rng.nextInt(GameConstants.gridSize);
      newGrid[r][c] = GridCell.empty;
    }
    setState(() {
      _state = _state.copyWith(grid: newGrid, gameOver: false);
      _state = _engine.refillTray(_state);
    });
  }

  void _injectPowerBlock(AdReward reward) {
    final power = reward == AdReward.bombPowerup
        ? PowerType.bomb
        : reward == AdReward.lightningPowerup
            ? PowerType.lightning
            : PowerType.rainbow;
    final shape = BlockShape(
      cells: const [[1]],
      color: widget.themeService.current.blockColors[_rng.nextInt(widget.themeService.current.blockColors.length)],
      power: power,
    );
    final newTray = List<BlockShape?>.from(_state.tray);
    final emptyIdx = newTray.indexWhere((s) => s == null);
    if (emptyIdx >= 0) {
      newTray[emptyIdx] = shape;
    } else {
      newTray[0] = shape;
    }
    setState(() => _state = _state.copyWith(tray: newTray));
  }

  void _emitVictoryConfetti() {
    final size = MediaQuery.of(context).size;
    _particles.emitConfettiRain(size, count: 80);
    _shakeAnim.forward(from: 0);
  }

  Future<void> _maybeShowTreasureChest() async {
    final lvl = _currentLevel;
    if (lvl == null) return;
    if (lvl.number % 5 != 0) return;
    final reward = await showTreasureChest(
      context,
      theme: widget.themeService.current,
      lang: widget.langService,
      storage: widget.storage,
    );
    if (reward > 0 && mounted) {
      setState(() => _state = _state.copyWith(coins: _state.coins + reward));
    }
  }

  void _showLevelComplete() {
    final lvl = _currentLevel;
    if (lvl == null) return;
    _recordStats();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _LevelCompleteDialog(
        level: lvl,
        score: _state.score,
        stars: _state.starsCollected,
        gems: _state.gemsCollected,
        diamonds: _state.diamondsCollected,
        theme: widget.themeService.current,
        lang: widget.langService,
        hasNext: lvl.number < Levels.all.length,
        onNext: () {
          Navigator.pop(ctx);
          Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => GameScreen(
              themeService: widget.themeService,
              langService: widget.langService,
              audioService: widget.audioService,
              missionsService: widget.missionsService,
              adsService: widget.adsService,
              storage: widget.storage,
              mode: GameMode.levels,
              levelService: widget.levelService,
              levelNumber: lvl.number + 1,
            ),
          ));
        },
        onMap: () async {
          Navigator.pop(ctx);
          await _maybeShowTreasureChest();
          if (mounted) Navigator.pop(context);
        },
      ),
    );
  }

  void _recordStats() {
    if (_statsRecorded) return;
    _statsRecorded = true;
    final seconds = DateTime.now().difference(_gameStartTime).inSeconds;
    widget.statsService?.recordGame(
      score: _state.score,
      maxCombo: _maxComboThisGame,
      lines: _state.linesCleared,
      blocks: _blocksThisGame,
      stars: _state.starsCollected,
      gems: _state.gemsCollected,
      diamonds: _state.diamondsCollected,
      fevers: _feversThisGame,
      playSeconds: seconds,
    );
  }

  void _showGameOver() {
    _recordStats();
    widget.audioService.gameOver();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _GameOverDialog(
        score: _state.score,
        highScore: _state.highScore,
        coins: _state.coins,
        stars: _state.starsCollected,
        gems: _state.gemsCollected,
        mode: _state.mode,
        victory: _state.victory,
        theme: widget.themeService.current,
        lang: widget.langService,
        canContinue: _state.mode == GameMode.classic && !_state.victory,
        onWatchAd: () async {
          Navigator.pop(ctx);
          await _watchAdForReward(AdReward.continueGame);
        },
        onRestart: () {
          Navigator.pop(ctx);
          _restart();
        },
        onHome: () {
          Navigator.pop(ctx);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _restart() async {
    final hs = await widget.storage.getHighScore();
    final coins = await widget.storage.getCoins();
    setState(() {
      _state = GameState.initial(highScore: hs, coins: coins, mode: widget.mode);
      _state = _engine.refillTray(_state);
      _previousState = null;
    });
    _setLucy(LucyMood.happy, "Let's go!");
    _startTimerIfNeeded();
  }

  void _showPause() {
    showDialog<void>(
      context: context,
      builder: (ctx) => _PauseDialog(
        theme: widget.themeService.current,
        lang: widget.langService,
        onResume: () => Navigator.pop(ctx),
        onRestart: () { Navigator.pop(ctx); _restart(); },
        onHome: () { Navigator.pop(ctx); Navigator.pop(context); },
      ),
    );
  }

  void _showShop() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _AdRewardSheet(
        theme: widget.themeService.current,
        lang: widget.langService,
        onPick: (reward) async {
          Navigator.pop(ctx);
          await _watchAdForReward(reward);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.themeService.current;
    final lang = widget.langService;

    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: theme.background,
        body: SafeArea(
          child: Stack(
            children: [
              if (_state.isFever) _buildFeverGlow(theme),
              AnimatedBuilder(
                animation: _shakeAnim,
                builder: (context, child) {
                  final dx = sin(_shakeAnim.value * pi * 6) * 4 * (1 - _shakeAnim.value);
                  return Transform.translate(offset: Offset(dx, 0), child: child);
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) {
                    if (_draggingShape != null) _onDragUpdate(d.globalPosition);
                  },
                  onPanEnd: (_) {
                    if (_draggingShape != null) _onDragEnd();
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: ScorePanel(
                          score: _state.score,
                          highScore: _state.highScore,
                          coins: _state.coins,
                          combo: _state.combo,
                          isFever: _state.isFever,
                          theme: theme,
                          lang: lang,
                          onPause: _showPause,
                          mode: _state.mode,
                          timeLeftMs: _state.timeLeftMs,
                          stars: _state.starsCollected,
                          gems: _state.gemsCollected,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SizedBox(
                          height: 120,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _ActionChip(
                                    icon: Icons.undo_rounded,
                                    label: lang.t('تراجع', 'Undo'),
                                    theme: theme,
                                    enabled: _previousState != null,
                                    onTap: _previousState != null
                                        ? () => _watchAdForReward(AdReward.undo)
                                        : null,
                                  ),
                                  const SizedBox(height: 6),
                                  _ActionChip(
                                    icon: Icons.lightbulb_rounded,
                                    label: lang.t('تلميح', 'Hint'),
                                    theme: theme,
                                    enabled: _draggingShape == null,
                                    onTap: _draggingShape == null ? _showHint : null,
                                  ),
                                ],
                              ),
                              LucyCharacter(
                                avatar: widget.avatarService?.selected ?? AvatarType.lucy,
                                mood: _lucyMood,
                                size: 72,
                                speech: _lucySpeech,
                              ),
                              _ActionChip(
                                icon: Icons.movie_filter_rounded,
                                label: lang.t('مكافأة', 'Boost'),
                                theme: theme,
                                enabled: true,
                                onTap: _showShop,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (widget.mode == GameMode.levels && _currentLevel != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: GoalsStrip(
                            level: _currentLevel!,
                            stars: _state.starsCollected,
                            gems: _state.gemsCollected,
                            diamonds: _state.diamondsCollected,
                            lines: _state.linesCleared,
                            score: _state.score,
                            theme: theme,
                            lang: lang,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: AnimatedBuilder(
                          animation: _previewPulse,
                          builder: (_, __) => Container(
                            key: _boardKey,
                            child: GameBoard(
                              grid: _state.grid,
                              theme: theme,
                              hoverShape: _draggingShape,
                              hoverRow: _hoverRow,
                              hoverCol: _hoverCol,
                              hoverValid: _hoverValid,
                              clearingCells: _clearingCells,
                              clearAnimValue: _clearAnim.value,
                              previewRows: _previewRows,
                              previewCols: _previewCols,
                              previewPulse: _previewPulse.value,
                              hintCells: _hintCells,
                              hintColor: _hintColor,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _buildTray(theme),
                      const SizedBox(height: 8),
                      const FakeBannerAd(),
                    ],
                  ),
                ),
              ),
              Positioned.fill(child: ParticleSystem(controller: _particles)),
              if (_draggingShape != null && _pointerPosition != null)
                _buildDraggingPreview(theme),
              if (_floatingMsg != null && _floatingMsgPos != null)
                _buildFloatingMsg(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeverGlow(GameTheme theme) {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _feverAnim,
        builder: (_, __) => Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                const Color(0xFFFF9100).withValues(alpha: 0.18 * (1 - _feverAnim.value)),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTray(GameTheme theme) {
    return SizedBox(
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : MediaQuery.of(context).size.width;
          final cellSize = ((maxW - 24) / 3) / 5;
          return SizedBox(
            height: cellSize * 5 + 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(GameConstants.trayCount, (i) {
                final shape = _state.tray[i];
                if (shape == null) return SizedBox(width: cellSize * 5);
                final isDragging = _draggingTrayIndex == i;
                return _TraySlot(
                  shape: shape,
                  cellSize: cellSize,
                  isDragging: isDragging,
                  onDragStart: (globalPos) {
                    _onDragStart(i, shape, globalPos);
                  },
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDraggingPreview(GameTheme theme) {
    final shape = _draggingShape!;
    final boardRect = _boardRect();
    final boardCellSize = boardRect != null ? boardRect.width / GameConstants.gridSize : 30.0;
    final ghost = _ghostRect(shape, boardCellSize, _pointerPosition!);
    return Positioned(
      left: ghost.left,
      top: ghost.top,
      child: IgnorePointer(
        child: BlockWidget(shape: shape, cellSize: boardCellSize, opacity: 0.95),
      ),
    );
  }

  Widget _buildFloatingMsg(GameTheme theme) {
    return AnimatedBuilder(
      animation: _floatingMsgAnim,
      builder: (context, _) {
        final t = _floatingMsgAnim.value;
        return Positioned(
          left: _floatingMsgPos!.dx - 60,
          top: _floatingMsgPos!.dy - 80 * t,
          child: Opacity(
            opacity: 1 - t,
            child: Container(
              width: 120,
              alignment: Alignment.center,
              child: Text(
                _floatingMsg!,
                style: GoogleFonts.poppins(
                  color: theme.accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 28,
                  shadows: [
                    Shadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TraySlot extends StatelessWidget {
  final BlockShape shape;
  final double cellSize;
  final bool isDragging;
  final void Function(Offset globalPos) onDragStart;
  final void Function(Offset globalPos) onDragUpdate;
  final VoidCallback onDragEnd;

  const _TraySlot({
    required this.shape,
    required this.cellSize,
    required this.isDragging,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (d) => onDragStart(d.globalPosition),
      onPanUpdate: (d) => onDragUpdate(d.globalPosition),
      onPanEnd: (_) => onDragEnd(),
      child: Opacity(
        opacity: isDragging ? 0.3 : 1.0,
        child: BlockWidget(shape: shape, cellSize: cellSize),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final GameTheme theme;
  final bool enabled;
  final VoidCallback? onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.theme,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled ? theme.accent : theme.accent.withValues(alpha: 0.3);
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_arrow_rounded, size: 14, color: color),
            const SizedBox(width: 2),
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameOverDialog extends StatelessWidget {
  final int score;
  final int highScore;
  final int coins;
  final int stars;
  final int gems;
  final GameMode mode;
  final bool victory;
  final bool canContinue;
  final GameTheme theme;
  final LangService lang;
  final VoidCallback onWatchAd;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const _GameOverDialog({
    required this.score,
    required this.highScore,
    required this.coins,
    required this.stars,
    required this.gems,
    required this.mode,
    required this.victory,
    required this.canContinue,
    required this.theme,
    required this.lang,
    required this.onWatchAd,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final isNewHigh = score >= highScore && score > 0;
    String title;
    LucyMood mood;
    if (victory) {
      title = lang.t('فزت!', 'Victory!');
      mood = LucyMood.cheering;
    } else if (mode == GameMode.timeAttack) {
      title = lang.t('انتهى الوقت!', 'Time Up!');
      mood = LucyMood.excited;
    } else if (isNewHigh) {
      title = lang.t('رقم قياسي جديد!', 'New Best!');
      mood = LucyMood.cheering;
    } else {
      title = lang.t('انتهت اللعبة', 'Game Over');
      mood = LucyMood.worried;
    }

    return Dialog(
      backgroundColor: theme.boardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LucyCharacter(mood: mood, size: 90),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: theme.accent,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$score',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _statChip(Icons.star_rounded, const Color(0xFFFFD700), '$stars'),
                const SizedBox(width: 8),
                _statChip(Icons.diamond_rounded, const Color(0xFF00E5FF), '$gems'),
                const SizedBox(width: 8),
                _statChip(Icons.monetization_on, const Color(0xFFFFC107), '$coins'),
              ],
            ),
            const SizedBox(height: 16),
            if (canContinue)
              ElevatedButton.icon(
                onPressed: onWatchAd,
                icon: const Icon(Icons.movie_filter_rounded),
                label: Text(lang.t('شاهد إعلان واستكمل', 'Watch Ad to Continue')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            if (canContinue) const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRestart,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: theme.accent),
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(lang.t('من جديد', 'Restart')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onHome,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: BorderSide(color: Colors.white24),
                      minimumSize: const Size(0, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(lang.t('القائمة', 'Home')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _PauseDialog extends StatelessWidget {
  final GameTheme theme;
  final LangService lang;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const _PauseDialog({
    required this.theme,
    required this.lang,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: theme.boardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              lang.t('إيقاف مؤقت', 'Paused'),
              style: GoogleFonts.poppins(
                color: theme.accent,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onResume,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(lang.t('استكمال', 'Resume')),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onRestart,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: theme.accent),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(lang.t('من جديد', 'Restart')),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onHome,
              child: Text(lang.t('القائمة الرئيسية', 'Main Menu'),
                  style: const TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCompleteDialog extends StatelessWidget {
  final Level level;
  final int score;
  final int stars;
  final int gems;
  final int diamonds;
  final GameTheme theme;
  final LangService lang;
  final bool hasNext;
  final VoidCallback onNext;
  final VoidCallback onMap;

  const _LevelCompleteDialog({
    required this.level,
    required this.score,
    required this.stars,
    required this.gems,
    required this.diamonds,
    required this.theme,
    required this.lang,
    required this.hasNext,
    required this.onNext,
    required this.onMap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: theme.boardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LucyCharacter(mood: LucyMood.cheering, size: 100),
            const SizedBox(height: 8),
            ShaderMask(
              shaderCallback: (rect) => LinearGradient(
                colors: [theme.accent, const Color(0xFFFFD700)],
              ).createShader(rect),
              child: Text(
                lang.t('ليفل ${level.number} ✓', 'Level ${level.number} ✓'),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              lang.isArabic ? level.villageBuildAr : level.villageBuildEn,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: Color(0xFFFFD700), size: 22),
                  const SizedBox(width: 6),
                  Text(
                    '+${level.rewardCoins}',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFFFD700),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _stat(Icons.star_rounded, const Color(0xFFFFD700), '$stars'),
                const SizedBox(width: 8),
                _stat(Icons.diamond_rounded, const Color(0xFF00E5FF), '$gems'),
                const SizedBox(width: 8),
                _stat(Icons.auto_awesome_rounded, const Color(0xFFD500F9), '$diamonds'),
              ],
            ),
            const SizedBox(height: 18),
            if (hasNext)
              ElevatedButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.skip_next_rounded),
                label: Text(lang.t('الليفل التالي', 'Next Level')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            if (hasNext) const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onMap,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(lang.t('خريطة القرية', 'Village Map')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdRewardSheet extends StatelessWidget {
  final GameTheme theme;
  final LangService lang;
  final void Function(AdReward) onPick;

  const _AdRewardSheet({
    required this.theme,
    required this.lang,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final rewards = [
      AdReward.bombPowerup,
      AdReward.lightningPowerup,
      AdReward.rainbowPowerup,
      AdReward.shuffle,
      AdReward.coins50,
      AdReward.doubleCoins,
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.boardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              lang.t('شاهد إعلان واكسب مكافأة', 'Watch Ad for a Reward'),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rewards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (ctx, i) {
                final r = rewards[i];
                return InkWell(
                  onTap: () => onPick(r),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.accent.withValues(alpha: 0.3)),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(r.icon(), color: theme.accent, size: 32),
                        const SizedBox(height: 6),
                        Text(
                          lang.isArabic ? r.labelAr() : r.labelEn(),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow, color: Color(0xFF00C853), size: 12),
                              Text(' AD',
                                  style: TextStyle(
                                    color: Color(0xFF00C853),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
