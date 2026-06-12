import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _activeUserKey = 'activeUserNickname';

  Future<String?> loadActiveUserNickname() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_activeUserKey);
  }

  Future<void> saveActiveUserNickname(String nickname) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_activeUserKey, nickname);
  }

  Future<void> clearActiveUserNickname() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_activeUserKey);
  }
}
