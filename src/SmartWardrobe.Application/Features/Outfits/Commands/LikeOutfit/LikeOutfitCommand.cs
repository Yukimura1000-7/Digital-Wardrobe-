using MediatR;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Outfits.Commands.LikeOutfit;

public record LikeOutfitCommand(Guid OutfitId) : IRequest<Result<bool>>;
