import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saper/controllers/app_controller.dart';
import 'package:saper/models/difficulty.dart';
import 'package:saper/models/enums.dart';
import 'package:saper/models/platform.dart' as display;
import 'package:saper/models/save_state.dart';
import 'package:saper/models/settings.dart';
import 'package:saper/models/statistics.dart';
import 'package:saper/models/user.dart';
import 'package:saper/services/game_service.dart';
import 'package:saper/services/preferences_service.dart';
import 'package:saper/services/storage_service.dart';

void main() {
  late FakeStorageService storage;
  late AppController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = FakeStorageService();
    controller = AppController(
      storageService: storage,
      preferencesService: PreferencesService(),
      gameService: GameService(),
    );
  });

  test('creates a new profile and stores active user', () async {
    await controller.initialize();
    final result = await controller.login('Мария');

    expect(result.isValid, isTrue);
    expect(controller.currentUser?.nickname, 'Мария');
    expect(await PreferencesService().loadActiveUserNickname(), 'Мария');
    expect(storage.users.containsKey('мария'), isTrue);
  });

  test('opens an existing profile without replacing it', () async {
    final user = User.create('Мария');
    await storage.saveUser(user);

    await controller.initialize();
    await controller.login('Мария');

    expect(controller.currentUser, same(user));
    expect(storage.users.length, 1);
  });

  test('restores active user and unfinished game', () async {
    final user = User.create('Анна');
    await storage.saveUser(user);
    await storage.saveSettings(Settings.defaults(user.nickname));
    final session = GameService().createSession(
      userNickname: user.nickname,
      difficulty: Difficulty.low,
    );
    await storage.saveLastState(
      SaveState(
        userNickname: user.nickname,
        session: session,
        savedAt: DateTime.now(),
      ),
    );
    await PreferencesService().saveActiveUserNickname(user.nickname);

    await controller.initialize();

    expect(controller.currentUser?.nickname, user.nickname);
    expect(controller.activeSession?.difficulty.id, Difficulty.low.id);
  });

  test('logout clears only unfinished last game and keeps settings', () async {
    await controller.initialize();
    await controller.login('Мария');
    controller.startGame(Difficulty.low);

    await controller.logoutConfirmed();

    expect(controller.currentUser, isNull);
    expect(await storage.loadLastSave('Мария'), isNull);
    expect(await storage.loadSettings('Мария'), isNotNull);
  });

  test(
    'discarding an active game returns to start and removes its save',
    () async {
      await controller.initialize();
      await controller.login('Мария');
      controller.startGame(Difficulty.low);
      await controller.openCell(0, 0);

      await controller.discardActiveSession();

      expect(controller.activeSession, isNull);
      expect(await storage.loadLastSave('Мария'), isNull);
    },
  );

  test(
    'starts a game on every difficulty and autosaves after a move',
    () async {
      await controller.initialize();
      await controller.login('Мария');

      for (final difficulty in Difficulty.standard) {
        controller.startGame(difficulty);
        expect(controller.activeSession?.difficulty.id, difficulty.id);

        await controller.openCell(0, 0);

        final save = await storage.loadLastSave('Мария');
        expect(save?.session.difficulty.id, difficulty.id);
        expect(save?.session.minefield.cellAt(0, 0).hasMine, isFalse);
      }
    },
  );

  test('saves the current game when the app lifecycle is paused', () async {
    await controller.initialize();
    await controller.login('Мария');
    controller.startGame(Difficulty.low);

    await controller.saveOnLifecyclePause();

    final save = await storage.loadLastSave('Мария');
    expect(save, isNotNull);
    expect(save?.session.status, GameStatus.notStarted);
    expect(save?.session.difficulty.id, Difficulty.low.id);
  });

  test(
    'autosaves flags and action mode changes after the first move',
    () async {
      await controller.initialize();
      await controller.login('Мария');
      controller.startGame(Difficulty.low);
      await controller.openCell(0, 0);
      await controller.setActionMode(ActionMode.flag);
      final closedCell = controller.activeSession!.minefield.allCells
          .firstWhere((cell) => !cell.isOpen && !cell.hasMine);

      await controller.toggleFlag(closedCell.row, closedCell.column);

      final save = await storage.loadLastSave('Мария');
      expect(save?.session.actionMode, ActionMode.flag);
      expect(save?.session.flaggedCells, 1);
    },
  );

  test('records a loss in statistics when a mine is opened', () async {
    controller = AppController(
      storageService: storage,
      preferencesService: PreferencesService(),
      gameService: GameService(random: Random(1)),
    );
    await controller.initialize();
    await controller.login('Мария');
    controller.startGame(Difficulty.low);
    await controller.openCell(0, 0);
    final mine = controller.activeSession!.minefield.allCells.firstWhere(
      (cell) => cell.hasMine,
    );

    await controller.openCell(mine.row, mine.column);

    final statistics = await storage.loadStatistics('Мария', Difficulty.low.id);
    expect(controller.activeSession?.status, GameStatus.lost);
    expect(statistics.gamesPlayed, 1);
    expect(statistics.losses, 1);
    expect(statistics.wins, 0);
  });

  test('records a win in statistics when all safe cells are opened', () async {
    controller = AppController(
      storageService: storage,
      preferencesService: PreferencesService(),
      gameService: GameService(random: Random(1)),
    );
    await controller.initialize();
    await controller.login('Мария');
    controller.startGame(Difficulty.low);
    await controller.openCell(0, 0);

    for (final cell in controller.activeSession!.minefield.allCells.toList()) {
      if (controller.activeSession!.isFinished) {
        break;
      }
      final current = controller.activeSession!.minefield.cellAt(
        cell.row,
        cell.column,
      );
      if (!current.hasMine && !current.isOpen) {
        await controller.openCell(current.row, current.column);
      }
    }

    final statistics = await storage.loadStatistics('Мария', Difficulty.low.id);
    expect(controller.activeSession?.status, GameStatus.won);
    expect(statistics.gamesPlayed, 1);
    expect(statistics.wins, 1);
    expect(statistics.losses, 0);
    expect(statistics.bestScore, controller.activeSession?.score);
  });

  test('persists theme, music and display profile settings', () async {
    await controller.initialize();
    await controller.login('Мария');

    await controller.saveSettings(
      controller.settings!.copyWith(
        themeType: AppThemeType.purple,
        musicEnabled: false,
        platform: const display.Platform.computer(),
      ),
    );

    final settings = await storage.loadSettings('Мария');
    expect(settings?.themeType, AppThemeType.purple);
    expect(settings?.musicEnabled, isFalse);
    expect(settings?.platform.id, 'computer');
  });
}

class FakeStorageService implements StorageService {
  final users = <String, User>{};
  final settings = <String, Settings>{};
  final saves = <String, SaveState>{};
  final stats = <String, Statistics>{};

  @override
  Future<void> initialize() async {}

  @override
  Future<User?> findUserByNickname(String nickname) async =>
      users[_key(nickname)];

  @override
  Future<void> saveUser(User user) async {
    users[_key(user.nickname)] = user;
  }

  @override
  Future<Settings?> loadSettings(String userNickname) async =>
      settings[_key(userNickname)];

  @override
  Future<void> saveSettings(Settings settings) async {
    this.settings[_key(settings.userNickname)] = settings;
  }

  @override
  Future<SaveState?> loadLastSave(String userNickname) async =>
      saves[_key(userNickname)];

  @override
  Future<void> saveLastState(SaveState state) async {
    saves[_key(state.userNickname)] = state;
  }

  @override
  Future<void> deleteLastState(String userNickname) async {
    saves.remove(_key(userNickname));
  }

  @override
  Future<Statistics> loadStatistics(
    String userNickname,
    String difficultyId,
  ) async {
    return stats['${_key(userNickname)}:$difficultyId'] ??
        Statistics.empty(userNickname, difficultyId);
  }

  @override
  Future<List<Statistics>> loadAllStatistics(String userNickname) {
    return Future.wait([
      for (final difficulty in Difficulty.standard)
        loadStatistics(userNickname, difficulty.id),
    ]);
  }

  @override
  Future<void> saveStatistics(Statistics statistics) async {
    stats['${_key(statistics.userNickname)}:${statistics.difficultyId}'] =
        statistics;
  }

  String _key(String value) => value.trim().toLowerCase();
}
