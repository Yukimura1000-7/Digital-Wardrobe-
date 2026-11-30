using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.AddClothingItem;

public record AddClothingItemCommand(CreateClothingItemDto Item) : IRequest<Result<ClothingItemDto>>;
