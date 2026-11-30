using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.Application.Common.Interfaces;

public interface IWeatherService
{
    Task<WeatherSnapshot?> GetCurrentWeatherAsync(string city, CancellationToken cancellationToken = default);
}
