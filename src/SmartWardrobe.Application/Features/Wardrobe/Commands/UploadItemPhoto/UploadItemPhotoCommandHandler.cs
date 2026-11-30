using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.UploadItemPhoto;

public class UploadItemPhotoCommandHandler : IRequestHandler<UploadItemPhotoCommand, Result<ClothingItemDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IFileStorageService _fileStorage;

    public UploadItemPhotoCommandHandler(
        IApplicationDbContext context,
        ICurrentUserService currentUser,
        IFileStorageService fileStorage)
    {
        _context = context;
        _currentUser = currentUser;
        _fileStorage = fileStorage;
    }

    public async Task<Result<ClothingItemDto>> Handle(UploadItemPhotoCommand request, CancellationToken cancellationToken)
    {
        var item = await _context.ClothingItems
            .FirstOrDefaultAsync(ci => ci.Id == request.ItemId && ci.UserId == _currentUser.UserId, cancellationToken);

        if (item == null)
            throw new NotFoundException(nameof(Domain.Entities.ClothingItem), request.ItemId);

        // Upload the replacement first: if the file is rejected, the current photo is kept.
        var previousImageUrl = item.ImageUrl;
        var filePath = await _fileStorage.UploadFileAsync(request.FileStream, request.FileName, cancellationToken);
        item.ImageUrl = filePath;
        item.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync(cancellationToken);

        if (!string.IsNullOrEmpty(previousImageUrl))
            await _fileStorage.DeleteFileAsync(previousImageUrl, cancellationToken);

        return Result<ClothingItemDto>.Success(item.ToClothingItemDto());
    }
}
