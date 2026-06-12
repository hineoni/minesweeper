class Difficulty {
  const Difficulty({
    required this.id,
    required this.title,
    required this.rows,
    required this.columns,
    required this.mineCount,
    required this.timeLimitMinutes,
  });

  factory Difficulty.fromJson(Map<String, dynamic> json) {
    return Difficulty(
      id: json['id'] as String,
      title: json['title'] as String,
      rows: json['rows'] as int,
      columns: json['columns'] as int,
      mineCount: json['mineCount'] as int,
      timeLimitMinutes: json['timeLimitMinutes'] as int,
    );
  }

  final String id;
  final String title;
  final int rows;
  final int columns;
  final int mineCount;
  final int timeLimitMinutes;

  int get cellCount => rows * columns;

  static const low = Difficulty(
    id: 'low',
    title: 'Низкая',
    rows: 10,
    columns: 10,
    mineCount: 10,
    timeLimitMinutes: 10,
  );

  static const medium = Difficulty(
    id: 'medium',
    title: 'Средняя',
    rows: 20,
    columns: 20,
    mineCount: 60,
    timeLimitMinutes: 60,
  );

  static const high = Difficulty(
    id: 'high',
    title: 'Высокая',
    rows: 30,
    columns: 30,
    mineCount: 240,
    timeLimitMinutes: 180,
  );

  static const standard = [low, medium, high];

  static Difficulty byId(String id) {
    return standard.firstWhere(
      (difficulty) => difficulty.id == id,
      orElse: () => low,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'rows': rows,
      'columns': columns,
      'mineCount': mineCount,
      'timeLimitMinutes': timeLimitMinutes,
    };
  }
}
