import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/weather_info.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../domain/repositories/weather_repository.dart';

// States
abstract class WeatherState extends Equatable {
  const WeatherState();
  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final WeatherInfo weather;
  const WeatherLoaded(this.weather);
  @override
  List<Object?> get props => [weather];
}

class WeatherError extends WeatherState {
  final String message;
  const WeatherError(this.message);
}

// Cubit
class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository _repository;

  WeatherCubit(this._repository) : super(WeatherInitial());

  Future<void> loadWeather(String city) async {
    if (isClosed || city.trim().isEmpty) return;
    emit(WeatherLoading());
    try {
      final weather = await _repository.getCurrentWeather(city);
      if (isClosed) return;
      if (weather != null) {
        emit(WeatherLoaded(weather));
      } else {
        emit(const WeatherError('Could not load weather'));
      }
    } catch (e) {
      if (isClosed) return;
      emit(WeatherError(describeError(e)));
    }
  }
}
