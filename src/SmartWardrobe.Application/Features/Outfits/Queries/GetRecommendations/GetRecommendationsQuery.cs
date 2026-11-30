using MediatR;
using SmartWardrobe.Application.Features.Outfits.DTOs;

namespace SmartWardrobe.Application.Features.Outfits.Queries.GetRecommendations;

public record GetRecommendationsQuery(RecommendationRequestDto Request) : IRequest<List<OutfitDto>>;
