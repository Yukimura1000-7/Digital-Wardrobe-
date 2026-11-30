using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.UpdateClothingItem;

public class UpdateClothingItemCommandHandler : IRequestHandler<UpdateClothingItemCommand, Result<ClothingItemDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public UpdateClothingItemCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<Result<ClothingItemDto>> Handle(UpdateClothingItemCommand request, CancellationToken cancellationToken)
    {
        var item = await _context.ClothingItems
            .FirstOrDefaultAsync(ci => ci.Id == request.Id && ci.UserId == _currentUser.UserId, cancellationToken);

        if (item == null)
            throw new NotFoundException(nameof(Domain.Entities.ClothingItem), request.Id);

        var dto = request.Item;
        if (dto.Name != null) item.Name = dto.Name;
        if (dto.Brand != null) item.Brand = dto.Brand;
        if (dto.Category.HasValue) item.Category = dto.Category.Value;
        if (dto.Season.HasValue) item.Season = dto.Season.Value;
        if (dto.Style.HasValue) item.Style = dto.Style.Value;
        if (dto.Color.HasValue) item.Color = dto.Color.Value;
        if (dto.Pattern.HasValue) item.Pattern = dto.Pattern.Value;
        if (dto.Material.HasValue) item.Material = dto.Material.Value;
        if (dto.Notes != null) item.Notes = dto.Notes;
        if (dto.IsFavorite.HasValue) item.IsFavorite = dto.IsFavorite.Value;
        if (dto.Tags != null) item.Tags = dto.Tags;

        item.UpdatedAt = DateTime.UtcNow;
        await _context.SaveChangesAsync(cancellationToken);

        return Result<ClothingItemDto>.Success(item.ToClothingItemDto());
    }
}
