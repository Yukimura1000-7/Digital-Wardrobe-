using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.UploadItemPhoto;

public record UploadItemPhotoCommand(Guid ItemId, Stream FileStream, string FileName) : IRequest<Result<ClothingItemDto>>;
