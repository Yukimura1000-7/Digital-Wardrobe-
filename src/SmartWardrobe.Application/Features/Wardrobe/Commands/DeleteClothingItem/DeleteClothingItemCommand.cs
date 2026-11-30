using MediatR;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.DeleteClothingItem;

public record DeleteClothingItemCommand(Guid Id) : IRequest<Result<bool>>;
