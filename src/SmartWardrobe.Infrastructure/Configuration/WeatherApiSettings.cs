namespace SmartWardrobe.Infrastructure.Configuration;

public class WeatherApiSettings
{
    public const string SectionName = "WeatherApi";

    public string BaseUrl { get; set; } = string.Empty;
    public string ApiKey { get; set; } = string.Empty;
    public int CacheMinutes { get; set; } = 30;
}
