namespace SmartWardrobe.Infrastructure.Configuration;

public class FileStorageSettings
{
    public const string SectionName = "FileStorage";

    public string BasePath { get; set; } = "uploads";
    public long MaxFileSizeBytes { get; set; } = 10485760;
    public string[] AllowedExtensions { get; set; } = [".jpg", ".jpeg", ".png", ".webp"];
}
