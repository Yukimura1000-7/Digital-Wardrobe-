import 'package:equatable/equatable.dart';

class WeatherInfo extends Equatable {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String condition;
  final String city;
  final String? description;

  const WeatherInfo({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.city,
    this.description,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      temperature: (json['temperature'] as num).toDouble(),
      feelsLike: (json['feelsLike'] as num).toDouble(),
      humidity: json['humidity'],
      windSpeed: (json['windSpeed'] as num).toDouble(),
      condition: json['condition'].toString(),
      city: json['city'],
      description: json['description']?.toString(),
    );
  }

  @override
  List<Object?> get props => [temperature, condition, city];
}
