using FluentAssertions;
using SmartWardrobe.Application.Features.Outfits.Services;
using SmartWardrobe.Domain.Entities;
using SmartWardrobe.Domain.Enums;
using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.UnitTests.Application.Outfits;

public class OutfitScoringServiceTests
{
    private readonly OutfitScoringService _service = new();

    private static ClothingItem CreateItem(
        ClothingCategory category,
        ClothingColor color = ClothingColor.Black,
        ClothingStyle style = ClothingStyle.Casual,
        Season season = Season.AllYear,
        ClothingMaterial material = ClothingMaterial.Cotton)
    {
        return new ClothingItem
        {
            Id = Guid.NewGuid(),
            Name = $"Test {category}",
            Category = category,
            Color = color,
            Style = style,
            Season = season,
            Material = material,
            Pattern = ClothingPattern.Solid,
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        };
    }

    [Fact]
    public void GenerateRecommendations_WithMatchingItems_ShouldReturnResults()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.White, ClothingStyle.Casual),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Navy, ClothingStyle.Casual),
            CreateItem(ClothingCategory.Shoes, ClothingColor.Brown, ClothingStyle.Casual),
        };

        var results = _service.GenerateRecommendations(wardrobe, Mood.Relaxed, null, 5);

        results.Should().NotBeEmpty();
        results.First().Score.Should().BeGreaterThan(0);
    }

    [Fact]
    public void GenerateRecommendations_WithoutTopOrBottom_ShouldReturnEmpty()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Shoes),
            CreateItem(ClothingCategory.Accessories),
        };

        var results = _service.GenerateRecommendations(wardrobe, null, null);

        results.Should().BeEmpty();
    }

    [Fact]
    public void MatchedOutfit_ShouldScoreHigherThanMismatchedOutfit()
    {
        var matchedWardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.White, ClothingStyle.Casual),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Navy, ClothingStyle.Casual),
        };

        var mismatchedWardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.Red, ClothingStyle.Formal),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Green, ClothingStyle.Sporty),
        };

        var matchedResults = _service.GenerateRecommendations(matchedWardrobe, Mood.Relaxed, null, 1);
        var mismatchedResults = _service.GenerateRecommendations(mismatchedWardrobe, Mood.Relaxed, null, 1);

        matchedResults.Should().NotBeEmpty();
        mismatchedResults.Should().NotBeEmpty();
        matchedResults.First().Score.Should().BeGreaterThan(mismatchedResults.First().Score);
    }

    [Fact]
    public void RecentlyWornItems_ShouldBeExcluded()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.White),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Black),
        };

        // Mark both as recently worn
        wardrobe[0].LastWornAt = DateTime.UtcNow.AddHours(-1);
        wardrobe[1].LastWornAt = DateTime.UtcNow.AddHours(-1);

        var results = _service.GenerateRecommendations(wardrobe, null, null);
        results.Should().BeEmpty();
    }

    [Fact]
    public void GenerateRecommendations_WithDress_ShouldReturnDressOutfit()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Dress, ClothingColor.Black, ClothingStyle.Classic),
            CreateItem(ClothingCategory.Shoes, ClothingColor.Black, ClothingStyle.Classic),
        };

        var results = _service.GenerateRecommendations(wardrobe, Mood.Romantic, null, 5);

        results.Should().NotBeEmpty();
        results.Should().OnlyContain(outfit => outfit.Items.Any(item => item.Category == ClothingCategory.Dress));
    }

    [Fact]
    public void TransitionalWeather_ShouldAcceptItemsFromEitherSeason()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.White, ClothingStyle.Casual, Season.Winter),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Black, ClothingStyle.Casual, Season.Autumn),
        };

        // 5 degrees is treated as "Autumn or Winter"; an item from either season is valid.
        var weather = new WeatherSnapshot(5, 3, 70, 4, WeatherCondition.Cloudy, "Moscow");

        var results = _service.GenerateRecommendations(wardrobe, null, weather, 1);

        results.Should().NotBeEmpty();
    }

    [Fact]
    public void ColdWeather_ShouldPreferWarmMaterials()
    {
        var wardrobe = new List<ClothingItem>
        {
            CreateItem(ClothingCategory.Top, ClothingColor.Black, ClothingStyle.Casual, Season.Winter, ClothingMaterial.Wool),
            CreateItem(ClothingCategory.Bottom, ClothingColor.Navy, ClothingStyle.Casual, Season.Winter, ClothingMaterial.Wool),
            CreateItem(ClothingCategory.Outerwear, ClothingColor.Black, ClothingStyle.Casual, Season.Winter, ClothingMaterial.Wool),
        };

        var coldWeather = new WeatherSnapshot(-5, -10, 80, 5, WeatherCondition.Snow, "Moscow");

        var results = _service.GenerateRecommendations(wardrobe, null, coldWeather, 1);
        results.Should().NotBeEmpty();
        results.First().Score.Should().BeGreaterThan(0.5);
    }
}
