using System.Globalization;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Domain.Enums;
using SmartWardrobe.Domain.ValueObjects;
using SmartWardrobe.Infrastructure.Configuration;

namespace SmartWardrobe.Infrastructure.Services;

public class WeatherService : IWeatherService
{
    private readonly HttpClient _httpClient;
    private readonly WeatherApiSettings _settings;
    private readonly ICacheService _cache;
    private readonly ILogger<WeatherService> _logger;

    public WeatherService(
        HttpClient httpClient,
        IOptions<WeatherApiSettings> settings,
        ICacheService cache,
        ILogger<WeatherService> logger)
    {
        _httpClient = httpClient;
        _settings = settings.Value;
        _cache = cache;
        _logger = logger;
    }

    public async Task<WeatherSnapshot?> GetCurrentWeatherAsync(string city, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(city))
            return null;

        var normalizedCity = city.Trim();
        var cacheKey = $"weather:{normalizedCity.ToLowerInvariant()}";

        var cached = await TryGetCachedAsync(cacheKey, cancellationToken);
        if (cached != null) return cached;

        var weather = await TryOpenWeatherAsync(normalizedCity, cancellationToken);

        // OpenWeather keys can be rejected (401) or not configured yet. Open-Meteo is a
        // free fallback so the weather card keeps working instead of turning into an error.
        if (weather is null)
        {
            _logger.LogInformation("OpenWeather unavailable for {City}; trying Open-Meteo fallback.", normalizedCity);
            weather = await TryOpenMeteoAsync(normalizedCity, cancellationToken);
        }

        if (weather is null) return null;

        await TryCacheAsync(cacheKey, weather, cancellationToken);
        return weather;
    }

    private async Task<WeatherSnapshot?> TryOpenWeatherAsync(string city, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(_settings.BaseUrl) || string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            _logger.LogWarning("OpenWeather is not configured (WeatherApi:BaseUrl / WeatherApi:ApiKey).");
            return null;
        }

        try
        {
            var url = $"{_settings.BaseUrl.TrimEnd('/')}/weather?q={Uri.EscapeDataString(city)}&appid={Uri.EscapeDataString(_settings.ApiKey)}&units=metric";
            var response = await _httpClient.GetAsync(url, cancellationToken);

            if (!response.IsSuccessStatusCode)
            {
                _logger.LogWarning("OpenWeather returned {StatusCode} for city {City}", response.StatusCode, city);
                return null;
            }

            var json = await response.Content.ReadFromJsonAsync<JsonElement>(cancellationToken: cancellationToken);
            var resolvedCity = json.TryGetProperty("name", out var nameProperty)
                ? nameProperty.GetString() ?? city
                : city;
            var weatherArray = json.GetProperty("weather");
            var current = weatherArray[0];

            return new WeatherSnapshot(
                Temperature: json.GetProperty("main").GetProperty("temp").GetDouble(),
                FeelsLike: json.GetProperty("main").GetProperty("feels_like").GetDouble(),
                Humidity: json.GetProperty("main").GetProperty("humidity").GetInt32(),
                WindSpeed: json.GetProperty("wind").GetProperty("speed").GetDouble(),
                Condition: MapWeatherCondition(current.GetProperty("main").GetString() ?? ""),
                City: resolvedCity,
                Description: current.TryGetProperty("description", out var description)
                    ? description.GetString()
                    : null
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "OpenWeather request failed for city {City}", city);
            return null;
        }
    }

    private async Task<WeatherSnapshot?> TryOpenMeteoAsync(string city, CancellationToken cancellationToken)
    {
        try
        {
            var geocodingUrl =
                $"https://geocoding-api.open-meteo.com/v1/search?name={Uri.EscapeDataString(city)}&count=1&language=en&format=json";
            using var geocodingResponse = await _httpClient.GetAsync(geocodingUrl, cancellationToken);
            if (!geocodingResponse.IsSuccessStatusCode) return null;

            var geocoding = await geocodingResponse.Content.ReadFromJsonAsync<JsonElement>(
                cancellationToken: cancellationToken);
            if (!geocoding.TryGetProperty("results", out var results) ||
                results.ValueKind != JsonValueKind.Array ||
                results.GetArrayLength() == 0)
                return null;

            var place = results[0];
            var latitude = place.GetProperty("latitude").GetDouble();
            var longitude = place.GetProperty("longitude").GetDouble();
            var resolvedCity = place.TryGetProperty("name", out var nameProperty)
                ? nameProperty.GetString() ?? city
                : city;

            var latitudeText = latitude.ToString("G", CultureInfo.InvariantCulture);
            var longitudeText = longitude.ToString("G", CultureInfo.InvariantCulture);
            var forecastUrl =
                $"https://api.open-meteo.com/v1/forecast?latitude={latitudeText}&longitude={longitudeText}" +
                "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto";

            using var forecastResponse = await _httpClient.GetAsync(forecastUrl, cancellationToken);
            if (!forecastResponse.IsSuccessStatusCode) return null;

            var forecast = await forecastResponse.Content.ReadFromJsonAsync<JsonElement>(
                cancellationToken: cancellationToken);
            var current = forecast.GetProperty("current");
            var code = current.GetProperty("weather_code").GetInt32();

            return new WeatherSnapshot(
                Temperature: current.GetProperty("temperature_2m").GetDouble(),
                FeelsLike: current.GetProperty("apparent_temperature").GetDouble(),
                Humidity: current.GetProperty("relative_humidity_2m").GetInt32(),
                WindSpeed: current.GetProperty("wind_speed_10m").GetDouble(),
                Condition: MapWmoCode(code),
                City: resolvedCity,
                Description: DescribeWmoCode(code)
            );
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Open-Meteo fallback failed for city {City}", city);
            return null;
        }
    }

    private async Task<WeatherSnapshot?> TryGetCachedAsync(string key, CancellationToken cancellationToken)
    {
        try
        {
            return await _cache.GetAsync<WeatherSnapshot>(key, cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
            // Weather is a nice-to-have: a Redis outage must not break profiles/recommendations.
            _logger.LogWarning(ex, "Could not read weather from the cache.");
            return null;
        }
    }

    private async Task TryCacheAsync(string key, WeatherSnapshot weather, CancellationToken cancellationToken)
    {
        try
        {
            var minutes = Math.Max(1, _settings.CacheMinutes);
            await _cache.SetAsync(key, weather, TimeSpan.FromMinutes(minutes), cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogWarning(ex, "Could not cache weather data.");
        }
    }

    private static WeatherCondition MapWeatherCondition(string condition)
    {
        return condition.ToLowerInvariant() switch
        {
            "clear" => WeatherCondition.Clear,
            "clouds" => WeatherCondition.Cloudy,
            "rain" => WeatherCondition.Rain,
            "drizzle" => WeatherCondition.Drizzle,
            "thunderstorm" => WeatherCondition.Thunderstorm,
            "snow" => WeatherCondition.Snow,
            "mist" or "fog" or "haze" => WeatherCondition.Fog,
            "squall" or "tornado" => WeatherCondition.Windy,
            "smoke" or "dust" or "sand" or "ash" => WeatherCondition.Cloudy,
            "hail" => WeatherCondition.Hail,
            _ => WeatherCondition.Cloudy
        };
    }

    private static WeatherCondition MapWmoCode(int code)
    {
        return code switch
        {
            0 => WeatherCondition.Clear,
            1 or 2 or 3 => WeatherCondition.Cloudy,
            45 or 48 => WeatherCondition.Fog,
            51 or 53 or 55 or 56 or 57 => WeatherCondition.Drizzle,
            61 or 63 or 65 or 66 or 67 or 80 or 81 or 82 => WeatherCondition.Rain,
            71 or 73 or 75 or 77 or 85 or 86 => WeatherCondition.Snow,
            95 or 96 or 99 => WeatherCondition.Thunderstorm,
            _ => WeatherCondition.Cloudy
        };
    }

    private static string DescribeWmoCode(int code)
    {
        return code switch
        {
            0 => "clear sky",
            1 => "mainly clear",
            2 => "partly cloudy",
            3 => "overcast",
            45 or 48 => "fog",
            51 or 53 or 55 or 56 or 57 => "drizzle",
            61 or 63 or 65 or 66 or 67 => "rain",
            71 or 73 or 75 or 77 => "snow",
            80 or 81 or 82 => "rain showers",
            85 or 86 => "snow showers",
            95 or 96 or 99 => "thunderstorm",
            _ => "cloudy"
        };
    }
}
