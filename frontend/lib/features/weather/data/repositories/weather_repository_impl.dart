import '../../domain/entities/weather_info.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource _remoteDataSource;

  WeatherRepositoryImpl(this._remoteDataSource);

  @override
  Future<WeatherInfo?> getCurrentWeather(String city) async {
    final data = await _remoteDataSource.getCurrentWeather(city);
    if (data == null) return null;
    return WeatherInfo.fromJson(data);
  }
}
