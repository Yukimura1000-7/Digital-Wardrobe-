using MediatR;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.GetClothingItem;

public record GetClothingItemQuery(Guid Id) : IRequest<ClothingItemDto>;
