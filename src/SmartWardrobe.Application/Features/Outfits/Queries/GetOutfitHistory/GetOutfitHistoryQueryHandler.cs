using MediatR;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Mappings;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Outfits.DTOs;

namespace SmartWardrobe.Application.Features.Outfits.Queries.GetOutfitHistory;

public class GetOutfitHistoryQueryHandler : IRequestHandler<GetOutfitHistoryQuery, PaginatedList<OutfitDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public GetOutfitHistoryQueryHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<PaginatedList<OutfitDto>> Handle(GetOutfitHistoryQuery request, CancellationToken cancellationToken)
    {
        var pageNumber = Math.Max(1, request.PageNumber);
        var pageSize = Math.Clamp(request.PageSize, 1, 100);

        var baseQuery = _context.Outfits
            .Where(o => o.UserId == _currentUser.UserId)
            .OrderByDescending(o => o.CreatedAt)
            .ThenByDescending(o => o.Id);

        var totalCount = await baseQuery.CountAsync(cancellationToken);
        var outfitIds = await baseQuery
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .Select(o => o.Id)
            .ToListAsync(cancellationToken);

        if (outfitIds.Count == 0)
            return new PaginatedList<OutfitDto>(new List<OutfitDto>(), totalCount, pageNumber, pageSize);

        // Page over parent rows first. Paginating a projection that contains a
        // collection (OutfitItems) would apply OFFSET to the joined rows and could
        // split one outfit across pages.
        var outfits = await _context.Outfits
            .Where(o => outfitIds.Contains(o.Id))
            .OrderByDescending(o => o.CreatedAt)
            .ThenByDescending(o => o.Id)
            .ToOutfitDtos()
            .ToListAsync(cancellationToken);

        return new PaginatedList<OutfitDto>(outfits, totalCount, pageNumber, pageSize);
    }
}
