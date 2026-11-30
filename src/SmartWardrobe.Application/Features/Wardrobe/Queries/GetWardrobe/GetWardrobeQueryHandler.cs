using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Queries.GetWardrobe;

public class GetWardrobeQueryHandler : IRequestHandler<GetWardrobeQuery, PaginatedList<ClothingItemDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public GetWardrobeQueryHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<PaginatedList<ClothingItemDto>> Handle(GetWardrobeQuery request, CancellationToken cancellationToken)
    {
        var filter = request.Filter;
        var query = _context.ClothingItems
            .Where(ci => ci.UserId == _currentUser.UserId);

        if (filter.Category.HasValue)
            query = query.Where(ci => ci.Category == filter.Category.Value);

        if (filter.Season.HasValue && filter.Season.Value != Domain.Enums.Season.None)
            query = query.Where(ci => ci.Season.HasFlag(filter.Season.Value));

        if (filter.Style.HasValue)
            query = query.Where(ci => ci.Style == filter.Style.Value);

        if (filter.Color.HasValue)
            query = query.Where(ci => ci.Color == filter.Color.Value);

        if (filter.IsFavorite.HasValue)
            query = query.Where(ci => ci.IsFavorite == filter.IsFavorite.Value);

        if (!string.IsNullOrWhiteSpace(filter.SearchTerm))
        {
            var rawTerm = filter.SearchTerm.Trim();
            var term = rawTerm.ToLowerInvariant();
            query = query.Where(ci =>
                ci.Name.ToLower().Contains(term) ||
                (ci.Brand != null && ci.Brand.ToLower().Contains(term)) ||
                ci.Tags.Contains(rawTerm) ||
                ci.Tags.Contains(term));
        }

        query = query.OrderByDescending(ci => ci.CreatedAt);

        return await PaginatedList<ClothingItemDto>.CreateAsync(
            query.ToClothingItemDtos(),
            filter.PageNumber,
            filter.PageSize,
            cancellationToken);
    }
}
