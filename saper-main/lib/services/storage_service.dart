import '../models/save_state.dart';
import '../models/settings.dart';
import '../models/statistics.dart';
import '../models/user.dart';

abstract class StorageService {
  Future<void> initialize();

  Future<User?> findUserByNickname(String nickname);

  Future<void> saveUser(User user);

  Future<Settings?> loadSettings(String userNickname);

  Future<void> saveSettings(Settings settings);

  Future<SaveState?> loadLastSave(String userNickname);

  Future<void> saveLastState(SaveState state);

  Future<void> deleteLastState(String userNickname);

  Future<Statistics> loadStatistics(String userNickname, String difficultyId);

  Future<List<Statistics>> loadAllStatistics(String userNickname);

  Future<void> saveStatistics(Statistics statistics);
}
