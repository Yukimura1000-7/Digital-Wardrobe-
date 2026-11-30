using SmartWardrobe.Application.Features.Auth.DTOs;
using SmartWardrobe.Application.Features.Outfits.DTOs;
using SmartWardrobe.Application.Features.Profile.DTOs;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Common.Mappings;

/// <summary>
/// Explicit, allocation-friendly DTO mapping. The project used AutoMapper previously;
/// removing it keeps the dependency tree free of a package with open DoS advisories and
/// makes the projection used by EF Core queries easy to inspect.
/// </summary>
public static class DtoMapper
{
    public static UserDto ToUserDto(this User user)
    {
        return new UserDto
        {
            Id = user.Id,
            Email = user.Email,
            FirstName = user.FirstName,
            LastName = user.LastName,
            AvatarUrl = user.AvatarUrl,
            City = user.City
        };
    }

    public static ClothingItemDto ToClothingItemDto(this ClothingItem item)
    {
        return new ClothingItemDto
        {
            Id = item.Id,
            Name = item.Name,
            Brand = item.Brand,
            Category = item.Category,
            Season = item.Season,
            Style = item.Style,
            Color = item.Color,
            Pattern = item.Pattern,
            Material = item.Material,
            ImageUrl = item.ImageUrl,
            Notes = item.Notes,
            IsFavorite = item.IsFavorite,
            Tags = item.Tags,
            LastWornAt = item.LastWornAt,
            WearCount = item.WearCount,
            CreatedAt = item.CreatedAt
        };
    }

    public static IQueryable<ClothingItemDto> ToClothingItemDtos(this IQueryable<ClothingItem> query)
    {
        return query.Select(item => new ClothingItemDto
        {
            Id = item.Id,
            Name = item.Name,
            Brand = item.Brand,
            Category = item.Category,
            Season = item.Season,
            Style = item.Style,
            Color = item.Color,
            Pattern = item.Pattern,
            Material = item.Material,
            ImageUrl = item.ImageUrl,
            Notes = item.Notes,
            IsFavorite = item.IsFavorite,
            Tags = item.Tags,
            LastWornAt = item.LastWornAt,
            WearCount = item.WearCount,
            CreatedAt = item.CreatedAt
        });
    }

    public static OutfitDto ToOutfitDto(this Outfit outfit)
    {
        return new OutfitDto
        {
            Id = outfit.Id,
            Name = outfit.Name,
            Score = outfit.Score,
            IsLiked = outfit.IsLiked,
            IsDisliked = outfit.IsDisliked,
            WornAt = outfit.WornAt,
            WeatherInfo = outfit.WeatherInfo,
            CreatedAt = outfit.CreatedAt,
            Items = outfit.OutfitItems
                .Select(outfitItem => outfitItem.ClothingItem.ToClothingItemDto())
                .ToList()
        };
    }

    public static IQueryable<OutfitDto> ToOutfitDtos(this IQueryable<Outfit> query)
    {
        return query.Select(outfit => new OutfitDto
        {
            Id = outfit.Id,
            Name = outfit.Name,
            Score = outfit.Score,
            IsLiked = outfit.IsLiked,
            IsDisliked = outfit.IsDisliked,
            WornAt = outfit.WornAt,
            WeatherInfo = outfit.WeatherInfo,
            CreatedAt = outfit.CreatedAt,
            Items = outfit.OutfitItems
                .Select(outfitItem => new ClothingItemDto
                {
                    Id = outfitItem.ClothingItem.Id,
                    Name = outfitItem.ClothingItem.Name,
                    Brand = outfitItem.ClothingItem.Brand,
                    Category = outfitItem.ClothingItem.Category,
                    Season = outfitItem.ClothingItem.Season,
                    Style = outfitItem.ClothingItem.Style,
                    Color = outfitItem.ClothingItem.Color,
                    Pattern = outfitItem.ClothingItem.Pattern,
                    Material = outfitItem.ClothingItem.Material,
                    ImageUrl = outfitItem.ClothingItem.ImageUrl,
                    Notes = outfitItem.ClothingItem.Notes,
                    IsFavorite = outfitItem.ClothingItem.IsFavorite,
                    Tags = outfitItem.ClothingItem.Tags,
                    LastWornAt = outfitItem.ClothingItem.LastWornAt,
                    WearCount = outfitItem.ClothingItem.WearCount,
                    CreatedAt = outfitItem.ClothingItem.CreatedAt
                })
                .ToList()
        });
    }

    public static StyleProfileDto ToStyleProfileDto(this StyleProfile styleProfile)
    {
        return new StyleProfileDto
        {
            Id = styleProfile.Id,
            PreferredStyles = styleProfile.PreferredStyles,
            PreferredColors = styleProfile.PreferredColors,
            Sizes = styleProfile.Sizes,
            DefaultMood = styleProfile.DefaultMood,
            PreferComfort = styleProfile.PreferComfort,
            AvoidRepetition = styleProfile.AvoidRepetition
        };
    }

    public static ProfileDto ToProfileDto(this User user)
    {
        return new ProfileDto
        {
            Id = user.Id,
            Email = user.Email,
            FirstName = user.FirstName,
            LastName = user.LastName,
            AvatarUrl = user.AvatarUrl,
            City = user.City,
            StyleProfile = user.StyleProfile?.ToStyleProfileDto()
        };
    }
}
