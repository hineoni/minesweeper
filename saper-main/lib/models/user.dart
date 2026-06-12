import 'validation_result.dart';

class User {
  const User({required this.nickname, required this.createdAt});

  factory User.create(String nickname) {
    return User(nickname: nickname.trim(), createdAt: DateTime.now());
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      nickname: json['nickname'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String nickname;
  final DateTime createdAt;

  static ValidationResult validateNickname(String value) {
    final nickname = value.trim();
    if (nickname.length < 3) {
      return const ValidationResult.invalid(
        'Никнейм должен быть не короче 3 символов',
      );
    }
    if (!RegExp(r'^[A-Za-zА-Яа-яЁё]+$').hasMatch(nickname)) {
      return const ValidationResult.invalid(
        'Никнейм должен содержать только буквы',
      );
    }
    return const ValidationResult.valid();
  }

  Map<String, dynamic> toJson() {
    return {'nickname': nickname, 'createdAt': createdAt.toIso8601String()};
  }
}
