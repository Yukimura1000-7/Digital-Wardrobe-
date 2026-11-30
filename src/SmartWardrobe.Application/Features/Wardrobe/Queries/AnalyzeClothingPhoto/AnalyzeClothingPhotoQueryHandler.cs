using MediatR;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.AnalyzeClothingPhoto;

public class AnalyzeClothingPhotoQueryHandler : IRequestHandler<AnalyzeClothingPhotoQuery, ClothingPhotoAnalysisDto?>
{
    private readonly IClothingPhotoAnalyzer _analyzer;

    public AnalyzeClothingPhotoQueryHandler(IClothingPhotoAnalyzer analyzer)
    {
        _analyzer = analyzer;
    }

    public Task<ClothingPhotoAnalysisDto?> Handle(
        AnalyzeClothingPhotoQuery request,
        CancellationToken cancellationToken)
    {
        return _analyzer.AnalyzeAsync(request.ImageStream, request.ContentType, cancellationToken);
    }
}
