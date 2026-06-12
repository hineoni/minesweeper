import 'enums.dart';
import 'platform.dart';

class Settings {
  const Settings({
    required this.userNickname,
    this.themeType = AppThemeType.light,
    this.musicEnabled = true,
    this.platform = const Platform.phone(),
    this.themeAssetsPath = 'assets/themes',
  });

  factory Settings.defaults(String userNickname) {
    return Settings(userNickname: userNickname);
  }

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      userNickname: json['userNickname'] as String,
      themeType: AppThemeType.values.byName(json['themeType'] as String),
      musicEnabled: json['musicEnabled'] as bool,
      platform: Platform.fromJson(
        Map<String, dynamic>.from(json['platform'] as Map),
      ),
      themeAssetsPath: json['themeAssetsPath'] as String,
    );
  }

  final String userNickname;
  final AppThemeType themeType;
  final bool musicEnabled;
  final Platform platform;
  final String themeAssetsPath;

  Settings copyWith({
    AppThemeType? themeType,
    bool? musicEnabled,
    Platform? platform,
    String? themeAssetsPath,
  }) {
    return Settings(
      userNickname: userNickname,
      themeType: themeType ?? this.themeType,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      platform: platform ?? this.platform,
      themeAssetsPath: themeAssetsPath ?? this.themeAssetsPath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userNickname': userNickname,
      'themeType': themeType.name,
      'musicEnabled': musicEnabled,
      'platform': platform.toJson(),
      'themeAssetsPath': themeAssetsPath,
    };
  }
}
