using MediatR;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.DeleteClothingItem;

public class DeleteClothingItemCommandHandler : IRequestHandler<DeleteClothingItemCommand, Result<bool>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFileStorageService _fileStorage;

    public DeleteClothingItemCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser, IFileStorageService fileStorage)
    {
        _context = context;
        _currentUser = currentUser;
        _fileStorage = fileStorage;
    }

    public async Task<Result<bool>> Handle(DeleteClothingItemCommand request, CancellationToken cancellationToken)
    {
        var item = await _context.ClothingItems
            .FirstOrDefaultAsync(ci => ci.Id == request.Id && ci.UserId == _currentUser.UserId, cancellationToken);

        if (item == null)
            throw new NotFoundException(nameof(Domain.Entities.ClothingItem), request.Id);

        var imageUrl = item.ImageUrl;

        _context.ClothingItems.Remove(item);
        await _context.SaveChangesAsync(cancellationToken);

        // Remove the file only after the database change succeeded.
        if (!string.IsNullOrEmpty(imageUrl))
            await _fileStorage.DeleteFileAsync(imageUrl, cancellationToken);

        return Result<bool>.Success(true);
    }
}
