using Microsoft.Extensions.Options;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Infrastructure.Configuration;

namespace SmartWardrobe.Infrastructure.Services;

public class FileStorageService : IFileStorageService
{
    private readonly FileStorageSettings _settings;

    public FileStorageService(IOptions<FileStorageSettings> settings)
    {
        _settings = settings.Value;
    }

    public async Task<string> UploadFileAsync(Stream fileStream, string fileName, CancellationToken cancellationToken = default)
    {
        if (fileStream is null)
            throw new BadRequestException("File is empty.");

        if (string.IsNullOrWhiteSpace(fileName))
            throw new BadRequestException("File name is required.");

        var extension = Path.GetExtension(fileName).ToLowerInvariant();
        var allowedExtensions = _settings.AllowedExtensions ?? [];
        if (string.IsNullOrEmpty(extension) ||
            !allowedExtensions.Any(ext => string.Equals(ext, extension, StringComparison.OrdinalIgnoreCase)))
        {
            var allowed = allowedExtensions.Length > 0 ? string.Join(", ", allowedExtensions) : "none";
            throw new BadRequestException($"Unsupported file type. Allowed types: {allowed}.");
        }

        if (_settings.MaxFileSizeBytes > 0 && fileStream.CanSeek && fileStream.Length > _settings.MaxFileSizeBytes)
        {
            var maxMegabytes = Math.Max(1, _settings.MaxFileSizeBytes / (1024 * 1024));
            throw new BadRequestException($"File is too large. Maximum size is {maxMegabytes} MB.");
        }

        var uniqueFileName = $"{Guid.NewGuid()}{extension}";
        var relativePath = Path.Combine("images", DateTime.UtcNow.ToString("yyyy/MM"));
        var fullDir = Path.Combine(_settings.BasePath, relativePath);
        Directory.CreateDirectory(fullDir);

        var fullPath = Path.Combine(fullDir, uniqueFileName);

        // Never let a crafted file name escape the configured storage root.
        var basePath = Path.GetFullPath(_settings.BasePath);
        if (!IsInsideBasePath(basePath, Path.GetFullPath(fullPath)))
            throw new BadRequestException("Invalid file path.");

        await using (var fileStreamOut = new FileStream(fullPath, FileMode.CreateNew))
        {
            await fileStream.CopyToAsync(fileStreamOut, cancellationToken);
        }

        return Path.Combine(relativePath, uniqueFileName).Replace('\\', '/');
    }

    public Task DeleteFileAsync(string filePath, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(filePath))
            return Task.CompletedTask;

        var basePath = Path.GetFullPath(_settings.BasePath);
        var fullPath = Path.GetFullPath(Path.Combine(basePath, filePath));
        if (!IsInsideBasePath(basePath, fullPath))
            return Task.CompletedTask;

        try
        {
            if (File.Exists(fullPath))
                File.Delete(fullPath);
        }
        catch (IOException)
        {
            // A stale image should not make deleting/updating the item fail.
        }
        catch (UnauthorizedAccessException)
        {
            // Same as above: the database change is more important than the orphan file.
        }

        return Task.CompletedTask;
    }

    public string GetFileUrl(string filePath)
    {
        return $"/uploads/{filePath}";
    }

    private static bool IsInsideBasePath(string basePath, string fullPath)
    {
        var normalizedBase = basePath.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
        return fullPath.Equals(normalizedBase, StringComparison.Ordinal) ||
               fullPath.StartsWith(normalizedBase + Path.DirectorySeparatorChar, StringComparison.Ordinal);
    }
}
