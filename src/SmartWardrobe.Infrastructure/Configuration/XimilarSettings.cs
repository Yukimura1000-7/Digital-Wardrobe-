namespace SmartWardrobe.Infrastructure.Configuration;

public class XimilarSettings
{
    public const string SectionName = "Ximilar";

    public string BaseUrl { get; set; } = "https://api.ximilar.com";
    public string ApiToken { get; set; } = string.Empty;
    public int TimeoutSeconds { get; set; } = 25;
}
