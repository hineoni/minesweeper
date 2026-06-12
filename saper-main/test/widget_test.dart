import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saper/controllers/app_controller.dart';
import 'package:saper/main.dart';
import 'package:saper/models/difficulty.dart';
import 'package:saper/models/save_state.dart';
import 'package:saper/models/settings.dart';
import 'package:saper/models/statistics.dart';
import 'package:saper/models/user.dart';
import 'package:saper/services/game_service.dart';
import 'package:saper/services/preferences_service.dart';
import 'package:saper/services/storage_service.dart';

void main() {
  testWidgets('shows login screen before authentication', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(
      storageService: _FakeStorageService(),
      preferencesService: PreferencesService(),
      gameService: GameService(),
    );

    await tester.pumpWidget(MyApp(controller: controller));
    await tester.pump();
    await tester.pump();

    expect(find.text('Введите никнейм'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('validates nickname before opening the game screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(
      storageService: _FakeStorageService(),
      preferencesService: PreferencesService(),
      gameService: GameService(),
    );

    await tester.pumpWidget(MyApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Ян');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();

    expect(
      find.text('Никнейм должен быть не короче 3 символов'),
      findsOneWidget,
    );
    expect(find.text('Игра'), findsNothing);
  });

  testWidgets(
    'logs in and shows required main sections and difficulty picker',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final controller = AppController(
        storageService: _FakeStorageService(),
        preferencesService: PreferencesService(),
        gameService: GameService(),
      );

      await tester.pumpWidget(MyApp(controller: controller));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Мария');
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();

      expect(find.text('Игра'), findsWidgets);
      expect(find.text('Правила'), findsOneWidget);
      expect(find.text('Рекорды'), findsOneWidget);
      expect(find.text('Настройки'), findsOneWidget);
      expect(find.text('Сложность'), findsOneWidget);
      expect(find.text('Начать игру'), findsOneWidget);
    },
  );
}

class _FakeStorageService implements StorageService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> deleteLastState(String userNickname) async {}

  @override
  Future<User?> findUserByNickname(String nickname) async => null;

  @override
  Future<List<Statistics>> loadAllStatistics(String userNickname) async {
    return [
      for (final difficulty in Difficulty.standard)
        Statistics.empty(userNickname, difficulty.id),
    ];
  }

  @override
  Future<SaveState?> loadLastSave(String userNickname) async => null;

  @override
  Future<Settings?> loadSettings(String userNickname) async => null;

  @override
  Future<Statistics> loadStatistics(
    String userNickname,
    String difficultyId,
  ) async {
    return Statistics.empty(userNickname, difficultyId);
  }

  @override
  Future<void> saveLastState(SaveState state) async {}

  @override
  Future<void> saveSettings(Settings settings) async {}

  @override
  Future<void> saveStatistics(Statistics statistics) async {}

  @override
  Future<void> saveUser(User user) async {}
}
