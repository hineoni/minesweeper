import 'difficulty.dart';

class Platform {
  const Platform({
    required this.id,
    required this.title,
    required this.maxBoardExtent,
    required this.boardViewportHeight,
  });

  const Platform.phone()
    : id = 'phone',
      title = 'Телефон',
      maxBoardExtent = 840,
      boardViewportHeight = 360;

  const Platform.tablet()
    : id = 'tablet',
      title = 'Планшет',
      maxBoardExtent = 1080,
      boardViewportHeight = 520;

  const Platform.computer()
    : id = 'computer',
      title = 'Компьютер',
      maxBoardExtent = 1320,
      boardViewportHeight = 680;

  factory Platform.fromJson(Map<String, dynamic> json) {
    return byId(json['id'] as String);
  }

  final String id;
  final String title;
  final double maxBoardExtent;
  final double boardViewportHeight;

  static const standard = [
    Platform.phone(),
    Platform.tablet(),
    Platform.computer(),
  ];

  static Platform byId(String id) {
    return standard.firstWhere(
      (platform) => platform.id == id,
      orElse: () => const Platform.phone(),
    );
  }

  double cellSizeFor(Difficulty difficulty) {
    final longestSide = difficulty.rows > difficulty.columns
        ? difficulty.rows
        : difficulty.columns;
    return maxBoardExtent / longestSide;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'maxBoardExtent': maxBoardExtent,
      'boardViewportHeight': boardViewportHeight,
    };
  }
}
