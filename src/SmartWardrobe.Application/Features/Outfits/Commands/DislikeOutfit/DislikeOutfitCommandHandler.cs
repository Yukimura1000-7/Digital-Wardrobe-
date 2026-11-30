using MediatR;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Outfits.Commands.DislikeOutfit;

public class DislikeOutfitCommandHandler : IRequestHandler<DislikeOutfitCommand, Result<bool>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public DislikeOutfitCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<Result<bool>> Handle(DislikeOutfitCommand request, CancellationToken cancellationToken)
    {
        var outfit = await _context.Outfits
            .FirstOrDefaultAsync(o => o.Id == request.OutfitId && o.UserId == _currentUser.UserId, cancellationToken);

        if (outfit == null)
            throw new NotFoundException(nameof(Domain.Entities.Outfit), request.OutfitId);

        outfit.IsDisliked = true;
        outfit.IsLiked = false;
        outfit.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync(cancellationToken);
        return Result<bool>.Success(true);
    }
}
