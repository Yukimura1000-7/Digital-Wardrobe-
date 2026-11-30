import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'app_theme.dart';

class ThemeCubit extends Cubit<AppThemeType> {
  final Box _settingsBox;

  ThemeCubit(this._settingsBox)
      : super(AppTheme.fromId(
            _settingsBox.get('themeId', defaultValue: 'light') as String));

  void setTheme(AppThemeType type) {
    _settingsBox.put('themeId', type.name);
    emit(type);
  }
}
