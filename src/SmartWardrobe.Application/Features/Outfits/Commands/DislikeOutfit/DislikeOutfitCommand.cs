using MediatR;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Outfits.Commands.DislikeOutfit;

public record DislikeOutfitCommand(Guid OutfitId) : IRequest<Result<bool>>;
