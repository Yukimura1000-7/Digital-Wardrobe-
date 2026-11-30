using MediatR;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.AnalyzeClothingPhoto;

public record AnalyzeClothingPhotoQuery(Stream ImageStream, string ContentType) : IRequest<ClothingPhotoAnalysisDto?>;
