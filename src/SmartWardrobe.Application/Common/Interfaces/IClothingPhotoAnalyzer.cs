using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Common.Interfaces;

public interface IClothingPhotoAnalyzer
{
    Task<ClothingPhotoAnalysisDto?> AnalyzeAsync(
        Stream imageStream,
        string contentType,
        CancellationToken cancellationToken = default);
}
