import 'package:material_ui/material_ui.dart';

/// Theme dùng chung (sáng và tối). Đổi màu cả app ở [_seed].
class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF8D5524);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: brightness,
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
        ),
      );
}
