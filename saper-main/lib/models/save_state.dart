import 'game_session.dart';

class SaveState {
  const SaveState({
    required this.userNickname,
    required this.session,
    required this.savedAt,
  });

  factory SaveState.fromJson(Map<String, dynamic> json) {
    return SaveState(
      userNickname: json['userNickname'] as String,
      session: GameSession.fromJson(
        Map<String, dynamic>.from(json['session'] as Map),
      ),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }

  final String userNickname;
  final GameSession session;
  final DateTime savedAt;

  Map<String, dynamic> toJson() {
    return {
      'userNickname': userNickname,
      'session': session.toJson(),
      'savedAt': savedAt.toIso8601String(),
    };
  }
}
