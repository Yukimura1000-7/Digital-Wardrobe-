using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Application.Features.Wardrobe.Services;
using SmartWardrobe.Infrastructure.Configuration;

namespace SmartWardrobe.Infrastructure.Services;

/// <summary>
/// Calls Ximilar Photo Tagging + Dominant Colors with a server-side token.
/// The token never reaches the Flutter client.
/// </summary>
public class XimilarClothingPhotoAnalyzer : IClothingPhotoAnalyzer
{
    private readonly HttpClient _httpClient;
    private readonly XimilarSettings _settings;
    private readonly ILogger<XimilarClothingPhotoAnalyzer> _logger;

    public XimilarClothingPhotoAnalyzer(
        HttpClient httpClient,
        IOptions<XimilarSettings> settings,
        ILogger<XimilarClothingPhotoAnalyzer> logger)
    {
        _httpClient = httpClient;
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task<ClothingPhotoAnalysisDto?> AnalyzeAsync(
        Stream imageStream,
        string contentType,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(_settings.ApiToken))
        {
            _logger.LogWarning("Ximilar is not configured (Ximilar:ApiToken).");
            return null;
        }

        byte[] imageBytes;
        using (var buffer = new MemoryStream())
        {
            await imageStream.CopyToAsync(buffer, cancellationToken);
            imageBytes = buffer.ToArray();
        }

        if (imageBytes.Length == 0) return null;

        var mime = contentType.StartsWith("image/", StringComparison.OrdinalIgnoreCase)
            ? contentType
            : "image/jpeg";
        var dataUrl = $"data:{mime};base64,{Convert.ToBase64String(imageBytes)}";
        var baseUrl = _settings.BaseUrl.TrimEnd('/');

        var tagsTask = PostAsync(
            $"{baseUrl}/photo/tags/v2/tags",
            new
            {
                records = new[] { new { _base64 = dataUrl } },
                tagging_mode = "complex",
                lang = "en"
            },
            cancellationToken);

        var colorsTask = PostAsync(
            $"{baseUrl}/dom_colors/product/v2/dominantcolor",
            new
            {
                records = new[] { new { _base64 = dataUrl } },
                colors = 5
            },
            cancellationToken);

        await Task.WhenAll(tagsTask, colorsTask);
        var tagsRoot = await tagsTask;
        var colorsRoot = await colorsTask;

        if (tagsRoot is null && colorsRoot is null) return null;

        var tags = ReadTags(tagsRoot);
        var dominantColor = ReadDominantColor(colorsRoot);

        var analysis = XimilarTagMapper.Map(tags, dominantColor);
        _logger.LogInformation(
            "Ximilar analyzed clothing photo: category={Category}, color={Color}, type={ItemType}, confidence={Confidence}",
            analysis.Category,
            analysis.Color,
            analysis.ItemType,
            analysis.Confidence);

        return analysis;
    }

    private async Task<JsonElement?> PostAsync(string url, object payload, CancellationToken cancellationToken)
    {
        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, url);
            request.Headers.Authorization = new AuthenticationHeaderValue("Token", _settings.ApiToken);
            request.Content = JsonContent.Create(payload);

            using var response = await _httpClient.SendAsync(request, cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                var body = await response.Content.ReadAsStringAsync(cancellationToken);
                _logger.LogWarning(
                    "Ximilar returned {StatusCode} for {Url}: {Body}",
                    (int)response.StatusCode,
                    url,
                    body.Length > 500 ? body[..500] : body);
                return null;
            }

            await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
            using var document = await JsonDocument.ParseAsync(stream, cancellationToken: cancellationToken);
            return document.RootElement.Clone();
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Ximilar request failed for {Url}", url);
            return null;
        }
    }

    private static List<DetectedTag> ReadTags(JsonElement? root)
    {
        var result = new List<DetectedTag>();
        if (root is not { ValueKind: JsonValueKind.Object } document) return result;
        if (!document.TryGetProperty("records", out var records) ||
            records.ValueKind != JsonValueKind.Array ||
            records.GetArrayLength() == 0)
            return result;

        var record = records[0];
        if (!record.TryGetProperty("_tags", out var tags) || tags.ValueKind != JsonValueKind.Array)
            return result;

        foreach (var tag in tags.EnumerateArray())
        {
            if (!tag.TryGetProperty("name", out var name)) continue;
            if (!tag.TryGetProperty("prob", out var probability)) continue;
            if (name.GetString() is not { Length: > 0 } tagName) continue;

            result.Add(new DetectedTag(tagName, probability.GetDouble()));
        }

        return result;
    }

    private static string? ReadDominantColor(JsonElement? root)
    {
        if (root is not { ValueKind: JsonValueKind.Object } document) return null;
        if (!document.TryGetProperty("records", out var records) ||
            records.ValueKind != JsonValueKind.Array ||
            records.GetArrayLength() == 0)
            return null;

        var record = records[0];
        if (!record.TryGetProperty("_dominant_colors", out var dominant) ||
            dominant.ValueKind != JsonValueKind.Object)
            return null;
        if (!dominant.TryGetProperty("color_names_simple", out var simple) ||
            simple.ValueKind != JsonValueKind.Object)
            return null;

        var best = simple
            .EnumerateObject()
            .Select(property => (Name: property.Name, Probability: property.Value.GetDouble()))
            .OrderByDescending(item => item.Probability)
            .FirstOrDefault();

        return best.Name;
    }
}
