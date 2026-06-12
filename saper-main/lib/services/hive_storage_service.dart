import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/difficulty.dart';
import '../models/save_state.dart';
import '../models/settings.dart';
import '../models/statistics.dart';
import '../models/user.dart';
import 'storage_service.dart';

class HiveStorageService implements StorageService {
  static const usersBoxName = 'users';
  static const settingsBoxName = 'settings';
  static const savesBoxName = 'saves';
  static const statisticsBoxName = 'statistics';

  late final Box<String> _users;
  late final Box<String> _settings;
  late final Box<String> _saves;
  late final Box<String> _statistics;

  @override
  Future<void> initialize() async {
    _users = await Hive.openBox<String>(usersBoxName);
    _settings = await Hive.openBox<String>(settingsBoxName);
    _saves = await Hive.openBox<String>(savesBoxName);
    _statistics = await Hive.openBox<String>(statisticsBoxName);
  }

  @override
  Future<User?> findUserByNickname(String nickname) async {
    final encoded = _users.get(_normalize(nickname));
    if (encoded == null) {
      return null;
    }
    return User.fromJson(_decode(encoded));
  }

  @override
  Future<void> saveUser(User user) {
    return _users.put(_normalize(user.nickname), jsonEncode(user.toJson()));
  }

  @override
  Future<Settings?> loadSettings(String userNickname) async {
    final encoded = _settings.get(_normalize(userNickname));
    if (encoded == null) {
      return null;
    }
    return Settings.fromJson(_decode(encoded));
  }

  @override
  Future<void> saveSettings(Settings settings) {
    return _settings.put(
      _normalize(settings.userNickname),
      jsonEncode(settings.toJson()),
    );
  }

  @override
  Future<SaveState?> loadLastSave(String userNickname) async {
    final encoded = _saves.get(_normalize(userNickname));
    if (encoded == null) {
      return null;
    }
    return SaveState.fromJson(_decode(encoded));
  }

  @override
  Future<void> saveLastState(SaveState state) {
    return _saves.put(
      _normalize(state.userNickname),
      jsonEncode(state.toJson()),
    );
  }

  @override
  Future<void> deleteLastState(String userNickname) {
    return _saves.delete(_normalize(userNickname));
  }

  @override
  Future<Statistics> loadStatistics(
    String userNickname,
    String difficultyId,
  ) async {
    final encoded = _statistics.get(_statisticsKey(userNickname, difficultyId));
    if (encoded == null) {
      return Statistics.empty(userNickname, difficultyId);
    }
    return Statistics.fromJson(_decode(encoded));
  }

  @override
  Future<List<Statistics>> loadAllStatistics(String userNickname) {
    return Future.wait([
      for (final difficulty in Difficulty.standard)
        loadStatistics(userNickname, difficulty.id),
    ]);
  }

  @override
  Future<void> saveStatistics(Statistics statistics) {
    return _statistics.put(
      _statisticsKey(statistics.userNickname, statistics.difficultyId),
      jsonEncode(statistics.toJson()),
    );
  }

  Map<String, dynamic> _decode(String value) {
    return Map<String, dynamic>.from(jsonDecode(value) as Map);
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String _statisticsKey(String userNickname, String difficultyId) {
    return '${_normalize(userNickname)}:$difficultyId';
  }
}
