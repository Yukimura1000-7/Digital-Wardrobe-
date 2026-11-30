using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Outfits.DTOs;

namespace SmartWardrobe.Application.Features.Outfits.Queries.GetOutfitHistory;

public record GetOutfitHistoryQuery(int PageNumber = 1, int PageSize = 20) : IRequest<PaginatedList<OutfitDto>>;
