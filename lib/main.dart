import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'screens/lucy_intro_screen.dart';
import 'services/achievements_service.dart';
import 'services/ads_service.dart';
import 'services/audio_service.dart';
import 'services/avatar_service.dart';
import 'services/lang_service.dart';
import 'services/level_service.dart';
import 'services/missions_service.dart';
import 'services/stats_service.dart';
import 'services/storage_service.dart';
import 'services/streak_service.dart';
import 'services/theme_service.dart';
import 'widgets/lucy_character.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const LuBlockApp());
}

class LuBlockApp extends StatefulWidget {
  const LuBlockApp({super.key});

  @override
  State<LuBlockApp> createState() => _LuBlockAppState();
}

class _LuBlockAppState extends State<LuBlockApp> {
  final ThemeService _themeService = ThemeService();
  final LangService _langService = LangService();
  final AudioService _audioService = AudioService();
  final MissionsService _missionsService = MissionsService();
  final AdsService _adsService = createAdsService();
  final StorageService _storage = StorageService();
  final LevelService _levelService = LevelService();
  final StreakService _streakService = StreakService();
  final AvatarService _avatarService = AvatarService();
  final AchievementsService _achievementsService = AchievementsService();
  final StatsService _statsService = StatsService();

  bool _ready = false;
  bool _showIntro = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      _themeService.load(),
      _langService.load(),
      _audioService.load(),
      _missionsService.load(),
      _levelService.load(),
      _streakService.load(),
      _avatarService.load(),
      _achievementsService.load(),
      _statsService.load(),
      _adsService.init(),
    ]);
    await _streakService.recordPlay();
    if (mounted) {
      setState(() {
        _ready = true;
        _showIntro = !_levelService.introSeen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lu Block',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: Listenable.merge([_themeService, _langService, _levelService]),
        builder: (context, _) {
          if (!_ready) return const _SplashScreen();
          if (_showIntro) {
            return LucyIntroScreen(
              lang: _langService,
              levels: _levelService,
              onDone: () => setState(() => _showIntro = false),
            );
          }
          return HomeScreen(
            themeService: _themeService,
            langService: _langService,
            audioService: _audioService,
            missionsService: _missionsService,
            adsService: _adsService,
            storage: _storage,
            levelService: _levelService,
            streakService: _streakService,
            avatarService: _avatarService,
            achievementsService: _achievementsService,
            statsService: _statsService,
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LucyCharacter(mood: LucyMood.cheering, size: 140),
            const SizedBox(height: 24),
            ShaderMask(
              shaderCallback: (rect) => const LinearGradient(
                colors: [Color(0xFF00E5FF), Color(0xFFD500F9)],
              ).createShader(rect),
              child: Text(
                'LU BLOCK',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 30, height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(Color(0xFF00E5FF)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
