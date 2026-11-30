using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.AddClothingItem;

public class AddClothingItemCommandHandler : IRequestHandler<AddClothingItemCommand, Result<ClothingItemDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public AddClothingItemCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<Result<ClothingItemDto>> Handle(AddClothingItemCommand request, CancellationToken cancellationToken)
    {
        var item = new ClothingItem
        {
            Id = Guid.NewGuid(),
            Name = request.Item.Name,
            Brand = request.Item.Brand,
            Category = request.Item.Category,
            Season = request.Item.Season,
            Style = request.Item.Style,
            Color = request.Item.Color,
            Pattern = request.Item.Pattern,
            Material = request.Item.Material,
            Notes = request.Item.Notes,
            Tags = request.Item.Tags,
            UserId = _currentUser.UserId!.Value,
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        };

        _context.ClothingItems.Add(item);
        await _context.SaveChangesAsync(cancellationToken);

        return Result<ClothingItemDto>.Success(item.ToClothingItemDto());
    }
}
