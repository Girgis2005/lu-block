import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/lucy_character.dart';

class AvatarService extends ChangeNotifier {
  static const _key = 'lu_block_avatar';
  AvatarType _selected = AvatarType.lucy;
  AvatarType get selected => _selected;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final idx = p.getInt(_key) ?? 0;
    _selected = AvatarType.values[idx.clamp(0, AvatarType.values.length - 1)];
    notifyListeners();
  }

  Future<void> select(AvatarType a) async {
    _selected = a;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_key, a.index);
    notifyListeners();
  }

  bool isUnlocked(AvatarType a, int highestUnlockedLevel) {
    return highestUnlockedLevel >= a.unlockLevel();
  }
}
