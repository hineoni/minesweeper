import 'dart:async';

import '../models/game_session.dart';
import '../models/save_state.dart';
import 'storage_service.dart';

class AutoSaveService {
  AutoSaveService({
    required StorageService storageService,
    Duration interval = const Duration(seconds: 5),
  }) : _storageService = storageService,
       _interval = interval;

  final StorageService _storageService;
  final Duration _interval;
  Timer? _timer;
  GameSession? _session;

  void start(GameSession session) {
    _session = session;
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) => saveNow());
  }

  void updateSession(GameSession session) {
    _session = session;
    saveNow();
  }

  Future<void> saveNow() async {
    final session = _session;
    if (session == null || session.isFinished) {
      return;
    }
    await _storageService.saveLastState(
      SaveState(
        userNickname: session.userNickname,
        session: session,
        savedAt: DateTime.now(),
      ),
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _session = null;
  }
}
