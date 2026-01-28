import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 0)
class AppSettings extends HiveObject {
  @HiveField(0)
  String languageCode;

  @HiveField(1)
  bool isDarkMode;

  AppSettings({
    this.languageCode = 'zh',
    this.isDarkMode = false,
  });

  AppSettings copyWith({
    String? languageCode,
    bool? isDarkMode,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
