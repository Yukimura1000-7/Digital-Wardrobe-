using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Domain.ValueObjects;

public record WeatherSnapshot(
    double Temperature,
    double FeelsLike,
    int Humidity,
    double WindSpeed,
    WeatherCondition Condition,
    string City,
    string? Description = null);
