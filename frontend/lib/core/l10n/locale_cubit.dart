import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

class LocaleCubit extends Cubit<String> {
  final Box _settingsBox;

  LocaleCubit(this._settingsBox)
      : super(_settingsBox.get('locale', defaultValue: 'ru') as String);

  void setLocale(String locale) {
    _settingsBox.put('locale', locale);
    emit(locale);
  }
}
