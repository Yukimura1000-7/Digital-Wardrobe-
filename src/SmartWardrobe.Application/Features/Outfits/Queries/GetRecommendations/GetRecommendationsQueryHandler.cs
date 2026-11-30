using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Outfits.DTOs;
using SmartWardrobe.Application.Features.Outfits.Services;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Features.Outfits.Queries.GetRecommendations;

public class GetRecommendationsQueryHandler : IRequestHandler<GetRecommendationsQuery, List<OutfitDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly IWeatherService _weatherService;
    private readonly OutfitScoringService _scoringService;

    public GetRecommendationsQueryHandler(
        IApplicationDbContext context,
        ICurrentUserService currentUser,
        IWeatherService weatherService,
        OutfitScoringService scoringService)
    {
        _context = context;
        _currentUser = currentUser;
        _weatherService = weatherService;
        _scoringService = scoringService;
    }

    public async Task<List<OutfitDto>> Handle(GetRecommendationsQuery request, CancellationToken cancellationToken)
    {
        var wardrobe = await _context.ClothingItems
            .Where(ci => ci.UserId == _currentUser.UserId)
            .ToListAsync(cancellationToken);

        var city = request.Request.City?.Trim();
        if (string.IsNullOrEmpty(city))
        {
            var user = await _context.Users
                .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId, cancellationToken);
            city = user?.City;
        }

        var weather = !string.IsNullOrEmpty(city)
            ? await _weatherService.GetCurrentWeatherAsync(city, cancellationToken)
            : null;

        var count = Math.Clamp(request.Request.Count, 1, 20);
        var recommendations = _scoringService.GenerateRecommendations(
            wardrobe, request.Request.Mood, weather, count);

        var outfits = new List<OutfitDto>();
        foreach (var rec in recommendations)
        {
            var outfit = new Outfit
            {
                Id = Guid.NewGuid(),
                UserId = _currentUser.UserId!.Value,
                Score = rec.Score,
                WeatherInfo = weather != null ? $"{weather.City}: {weather.Temperature}°C, {weather.Condition}" : null,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
                OutfitItems = rec.Items.Select(item => new OutfitItem
                {
                    ClothingItemId = item.Id
                }).ToList()
            };

            _context.Outfits.Add(outfit);

            outfits.Add(new OutfitDto
            {
                Id = outfit.Id,
                Score = outfit.Score,
                WeatherInfo = outfit.WeatherInfo,
                CreatedAt = outfit.CreatedAt,
                Items = rec.Items.Select(i => i.ToClothingItemDto()).ToList()
            });
        }

        await _context.SaveChangesAsync(cancellationToken);

        return outfits;
    }
}
