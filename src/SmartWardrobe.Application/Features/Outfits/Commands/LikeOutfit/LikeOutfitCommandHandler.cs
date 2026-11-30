using MediatR;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Outfits.Commands.LikeOutfit;

public class LikeOutfitCommandHandler : IRequestHandler<LikeOutfitCommand, Result<bool>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public LikeOutfitCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<Result<bool>> Handle(LikeOutfitCommand request, CancellationToken cancellationToken)
    {
        var outfit = await _context.Outfits
            .Include(o => o.OutfitItems)
                .ThenInclude(oi => oi.ClothingItem)
            .FirstOrDefaultAsync(o => o.Id == request.OutfitId && o.UserId == _currentUser.UserId, cancellationToken);

        if (outfit == null)
            throw new NotFoundException(nameof(Domain.Entities.Outfit), request.OutfitId);

        var wasAlreadyLiked = outfit.IsLiked;
        outfit.IsLiked = true;
        outfit.IsDisliked = false;
        outfit.UpdatedAt = DateTime.UtcNow;

        // Repeated taps on "like" must not inflate the wear counter.
        if (!wasAlreadyLiked)
        {
            var wornAt = DateTime.UtcNow;
            outfit.WornAt = wornAt;

            foreach (var outfitItem in outfit.OutfitItems)
            {
                outfitItem.ClothingItem.LastWornAt = wornAt;
                outfitItem.ClothingItem.WearCount++;
            }
        }

        await _context.SaveChangesAsync(cancellationToken);
        return Result<bool>.Success(true);
    }
}
