import '../entities/weather_info.dart';

abstract class WeatherRepository {
  Future<WeatherInfo?> getCurrentWeather(String city);
}
