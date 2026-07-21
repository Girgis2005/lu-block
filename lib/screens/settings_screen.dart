import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';
import '../services/lang_service.dart';

class SettingsScreen extends StatefulWidget {
  final AudioService audioService;
  final LangService langService;

  const SettingsScreen({super.key, required this.audioService, required this.langService});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final lang = widget.langService;
    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E27),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            lang.t('الإعدادات', 'Settings'),
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: Text(lang.t('الصوت', 'Sound'),
                  style: const TextStyle(color: Colors.white)),
              value: widget.audioService.sound,
              onChanged: (v) async {
                await widget.audioService.setSound(v);
                setState(() {});
              },
            ),
            SwitchListTile(
              title: Text(lang.t('الاهتزاز', 'Haptics'),
                  style: const TextStyle(color: Colors.white)),
              value: widget.audioService.haptics,
              onChanged: (v) async {
                await widget.audioService.setHaptics(v);
                setState(() {});
              },
            ),
            ListTile(
              title: Text(lang.t('اللغة', 'Language'),
                  style: const TextStyle(color: Colors.white)),
              trailing: Text(lang.isArabic ? 'العربية' : 'English',
                  style: const TextStyle(color: Colors.white70)),
              onTap: () async {
                await lang.toggle();
                setState(() {});
              },
            ),
            const Divider(color: Colors.white12),
            ListTile(
              title: Text(lang.t('عن اللعبة', 'About'),
                  style: const TextStyle(color: Colors.white)),
              subtitle: Text('Lu Block v1.0.0',
                  style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
