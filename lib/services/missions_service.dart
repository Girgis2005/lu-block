import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'storage_service.dart';

enum MissionType { score, lines, combos, powers, place }

class Mission {
  final MissionType type;
  final int target;
  final int reward;
  int progress;
  bool claimed;

  Mission({
    required this.type,
    required this.target,
    required this.reward,
    this.progress = 0,
    this.claimed = false,
  });

  bool get done => progress >= target;

  Map<String, dynamic> toJson() => {
        't': type.index,
        'g': target,
        'r': reward,
        'p': progress,
        'c': claimed,
      };

  factory Mission.fromJson(Map<String, dynamic> j) => Mission(
        type: MissionType.values[j['t'] as int],
        target: j['g'] as int,
        reward: j['r'] as int,
        progress: j['p'] as int? ?? 0,
        claimed: j['c'] as bool? ?? false,
      );

  String labelAr() {
    switch (type) {
      case MissionType.score:
        return 'احرز $target نقطة';
      case MissionType.lines:
        return 'امسح $target صف/عمود';
      case MissionType.combos:
        return 'اعمل $target كومبو';
      case MissionType.powers:
        return 'فعّل $target قوة خاصة';
      case MissionType.place:
        return 'حط $target قطعة';
    }
  }

  String labelEn() {
    switch (type) {
      case MissionType.score:
        return 'Score $target points';
      case MissionType.lines:
        return 'Clear $target lines';
      case MissionType.combos:
        return 'Make $target combos';
      case MissionType.powers:
        return 'Trigger $target powers';
      case MissionType.place:
        return 'Place $target blocks';
    }
  }

  IconData icon() {
    switch (type) {
      case MissionType.score:
        return Icons.star_rounded;
      case MissionType.lines:
        return Icons.grid_view_rounded;
      case MissionType.combos:
        return Icons.local_fire_department_rounded;
      case MissionType.powers:
        return Icons.bolt_rounded;
      case MissionType.place:
        return Icons.add_box_rounded;
    }
  }
}

class MissionsService extends ChangeNotifier {
  List<Mission> _missions = [];
  final StorageService _storage = StorageService();
  final Random _rng = Random();

  List<Mission> get missions => _missions;

  Future<void> load() async {
    final today = _todayKey();
    final stored = await _storage.getMissionsDate();
    if (stored != today) {
      _missions = _generateDaily();
      await _persist();
      await _storage.setMissionsDate(today);
    } else {
      final raw = await _storage.getMissionsRaw();
      _missions = raw.map((s) => Mission.fromJson(jsonDecode(s) as Map<String, dynamic>)).toList();
      if (_missions.isEmpty) _missions = _generateDaily();
    }
    notifyListeners();
  }

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  List<Mission> _generateDaily() {
    return [
      Mission(type: MissionType.score, target: 1000 + _rng.nextInt(2000), reward: 50),
      Mission(type: MissionType.lines, target: 5 + _rng.nextInt(8), reward: 30),
      Mission(type: MissionType.place, target: 20 + _rng.nextInt(30), reward: 20),
    ];
  }

  Future<void> _persist() async {
    final raw = _missions.map((m) => jsonEncode(m.toJson())).toList();
    await _storage.setMissionsRaw(raw);
  }

  Future<void> trackScore(int total) async {
    var changed = false;
    for (final m in _missions) {
      if (m.type == MissionType.score && !m.done) {
        m.progress = total;
        changed = true;
      }
    }
    if (changed) {
      await _persist();
      notifyListeners();
    }
  }

  Future<void> trackEvent(MissionType type, int amount) async {
    var changed = false;
    for (final m in _missions) {
      if (m.type == type && !m.done) {
        m.progress += amount;
        changed = true;
      }
    }
    if (changed) {
      await _persist();
      notifyListeners();
    }
  }

  Future<int> claimAll() async {
    var total = 0;
    for (final m in _missions) {
      if (m.done && !m.claimed) {
        total += m.reward;
        m.claimed = true;
      }
    }
    if (total > 0) {
      await _persist();
      notifyListeners();
    }
    return total;
  }
}
