import 'package:flutter/foundation.dart';

import '../models/difficulty.dart';
import '../models/enums.dart';
import '../models/game_session.dart';
import '../models/settings.dart';
import '../models/statistics.dart';
import '../models/user.dart';
import '../models/validation_result.dart';
import '../services/auto_save_service.dart';
import '../services/game_service.dart';
import '../services/preferences_service.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required StorageService storageService,
    required PreferencesService preferencesService,
    required GameService gameService,
    AutoSaveService? autoSaveService,
  }) : _storageService = storageService,
       _preferencesService = preferencesService,
       _gameService = gameService,
       _autoSaveService =
           autoSaveService ?? AutoSaveService(storageService: storageService);

  final StorageService _storageService;
  final PreferencesService _preferencesService;
  final GameService _gameService;
  final AutoSaveService _autoSaveService;

  User? currentUser;
  Settings? settings;
  GameSession? activeSession;
  List<Statistics> statistics = const [];
  bool initialized = false;

  Future<void> initialize() async {
    await _storageService.initialize();
    final nickname = await _preferencesService.loadActiveUserNickname();
    if (nickname != null) {
      final user = await _storageService.findUserByNickname(nickname);
      if (user != null) {
        currentUser = user;
        settings =
            await _storageService.loadSettings(user.nickname) ??
            Settings.defaults(user.nickname);
        activeSession = (await _storageService.loadLastSave(
          user.nickname,
        ))?.session;
        statistics = await _storageService.loadAllStatistics(user.nickname);
        if (activeSession != null && !activeSession!.isFinished) {
          _autoSaveService.start(activeSession!);
        }
      }
    }
    initialized = true;
    notifyListeners();
  }

  Future<ValidationResult> login(String nickname) async {
    final validation = User.validateNickname(nickname);
    if (!validation.isValid) {
      return validation;
    }

    final existingUser = await _storageService.findUserByNickname(nickname);
    final user = existingUser ?? User.create(nickname);
    if (existingUser == null) {
      await _storageService.saveUser(user);
    }

    currentUser = user;
    settings =
        await _storageService.loadSettings(user.nickname) ??
        Settings.defaults(user.nickname);
    await _storageService.saveSettings(settings!);
    activeSession = (await _storageService.loadLastSave(
      user.nickname,
    ))?.session;
    statistics = await _storageService.loadAllStatistics(user.nickname);
    await _preferencesService.saveActiveUserNickname(user.nickname);
    if (activeSession != null && !activeSession!.isFinished) {
      _autoSaveService.start(activeSession!);
    }
    notifyListeners();
    return const ValidationResult.valid();
  }

  Future<void> logoutConfirmed() async {
    final user = currentUser;
    if (user == null) {
      return;
    }
    if (activeSession != null && !activeSession!.isFinished) {
      await _storageService.deleteLastState(user.nickname);
    }
    _autoSaveService.stop();
    await _preferencesService.clearActiveUserNickname();
    currentUser = null;
    settings = null;
    activeSession = null;
    statistics = const [];
    notifyListeners();
  }

  Future<void> saveSettings(Settings nextSettings) async {
    settings = nextSettings;
    await _storageService.saveSettings(nextSettings);
    notifyListeners();
  }

  void startGame(Difficulty difficulty) {
    final user = currentUser;
    if (user == null) {
      return;
    }
    activeSession = _gameService.createSession(
      userNickname: user.nickname,
      difficulty: difficulty,
    );
    _autoSaveService.start(activeSession!);
    notifyListeners();
  }

  Future<void> discardActiveSession() async {
    final user = currentUser;
    if (user != null && activeSession != null && !activeSession!.isFinished) {
      await _storageService.deleteLastState(user.nickname);
    }
    _autoSaveService.stop();
    activeSession = null;
    notifyListeners();
  }

  Future<void> openCell(int row, int column) async {
    final session = activeSession;
    if (session == null || session.isFinished) {
      return;
    }
    final result = _gameService.openCell(session, row, column);
    await _applySession(result.session);
  }

  Future<void> toggleFlag(int row, int column) async {
    final session = activeSession;
    if (session == null || session.isFinished) {
      return;
    }
    await _applySession(_gameService.toggleFlag(session, row, column));
  }

  Future<void> setActionMode(ActionMode mode) async {
    final session = activeSession;
    if (session == null) {
      return;
    }
    await _applySession(_gameService.setActionMode(session, mode));
  }

  Future<void> tickDuration() async {
    final session = activeSession;
    if (session == null || session.isFinished) {
      return;
    }
    await _applySession(
      _gameService.updateDuration(session, session.durationSeconds + 1),
      saveImmediately: false,
    );
  }

  Future<void> saveOnLifecyclePause() => _autoSaveService.saveNow();

  Future<void> _applySession(
    GameSession session, {
    bool saveImmediately = true,
  }) async {
    activeSession = session;
    if (session.isFinished) {
      await _recordStatistics(session);
      _autoSaveService.stop();
    } else if (saveImmediately) {
      _autoSaveService.updateSession(session);
    }
    notifyListeners();
  }

  Future<void> _recordStatistics(GameSession session) async {
    final current = await _storageService.loadStatistics(
      session.userNickname,
      session.difficulty.id,
    );
    final next = session.status == GameStatus.won
        ? current.recordWin(session)
        : current.recordLoss();
    await _storageService.saveStatistics(next);
    statistics = await _storageService.loadAllStatistics(session.userNickname);
  }
}
