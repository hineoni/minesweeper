import 'game_session.dart';

class Statistics {
  const Statistics({
    required this.userNickname,
    required this.difficultyId,
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.bestTimeSeconds,
    this.bestScore = 0,
  });

  factory Statistics.empty(String userNickname, String difficultyId) {
    return Statistics(userNickname: userNickname, difficultyId: difficultyId);
  }

  factory Statistics.fromJson(Map<String, dynamic> json) {
    return Statistics(
      userNickname: json['userNickname'] as String,
      difficultyId: json['difficultyId'] as String,
      gamesPlayed: json['gamesPlayed'] as int,
      wins: json['wins'] as int,
      losses: json['losses'] as int,
      bestTimeSeconds: json['bestTimeSeconds'] as int?,
      bestScore: json['bestScore'] as int,
    );
  }

  final String userNickname;
  final String difficultyId;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final int? bestTimeSeconds;
  final int bestScore;

  double get winRate {
    if (gamesPlayed == 0) {
      return 0;
    }
    return wins / gamesPlayed * 100;
  }

  Statistics recordWin(GameSession session) {
    return copyWith(
      gamesPlayed: gamesPlayed + 1,
      wins: wins + 1,
      bestTimeSeconds:
          bestTimeSeconds == null || session.durationSeconds < bestTimeSeconds!
          ? session.durationSeconds
          : bestTimeSeconds,
      bestScore: session.score > bestScore ? session.score : bestScore,
    );
  }

  Statistics recordLoss() {
    return copyWith(gamesPlayed: gamesPlayed + 1, losses: losses + 1);
  }

  Statistics copyWith({
    int? gamesPlayed,
    int? wins,
    int? losses,
    int? bestTimeSeconds,
    int? bestScore,
  }) {
    return Statistics(
      userNickname: userNickname,
      difficultyId: difficultyId,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      bestTimeSeconds: bestTimeSeconds ?? this.bestTimeSeconds,
      bestScore: bestScore ?? this.bestScore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userNickname': userNickname,
      'difficultyId': difficultyId,
      'gamesPlayed': gamesPlayed,
      'wins': wins,
      'losses': losses,
      'bestTimeSeconds': bestTimeSeconds,
      'bestScore': bestScore,
    };
  }
}
