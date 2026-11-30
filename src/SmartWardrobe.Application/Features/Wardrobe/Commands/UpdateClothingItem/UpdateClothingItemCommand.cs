using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.UpdateClothingItem;

public record UpdateClothingItemCommand(Guid Id, UpdateClothingItemDto Item) : IRequest<Result<ClothingItemDto>>;
