using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.GetClothingItem;

public class GetClothingItemQueryHandler : IRequestHandler<GetClothingItemQuery, ClothingItemDto>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public GetClothingItemQueryHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<ClothingItemDto> Handle(GetClothingItemQuery request, CancellationToken cancellationToken)
    {
        var item = await _context.ClothingItems
            .FirstOrDefaultAsync(ci => ci.Id == request.Id && ci.UserId == _currentUser.UserId, cancellationToken);

        if (item == null)
            throw new NotFoundException(nameof(Domain.Entities.ClothingItem), request.Id);

        return item.ToClothingItemDto();
    }
}
