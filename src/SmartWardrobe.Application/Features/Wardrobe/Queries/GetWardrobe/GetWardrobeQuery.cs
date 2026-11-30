using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.GetWardrobe;

public record GetWardrobeQuery(WardrobeFilterDto Filter) : IRequest<PaginatedList<ClothingItemDto>>;
