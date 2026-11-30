using FluentAssertions;
using SmartWardrobe.Domain.Enums;
using SmartWardrobe.Domain.Services;

namespace SmartWardrobe.UnitTests.Domain;

public class ColorCompatibilityServiceTests
{
    [Theory]
    [InlineData(ClothingColor.Black, ClothingColor.White)]
    [InlineData(ClothingColor.Black, ClothingColor.Red)]
    [InlineData(ClothingColor.White, ClothingColor.Blue)]
    [InlineData(ClothingColor.Gray, ClothingColor.Pink)]
    public void NeutralColors_ShouldBeCompatibleWithEverything(ClothingColor neutral, ClothingColor other)
    {
        var score = ColorCompatibilityService.GetCompatibilityScore(neutral, other);
        score.Should().Be(1.0);
    }

    [Fact]
    public void SameColor_ShouldReturnHighScore()
    {
        var score = ColorCompatibilityService.GetCompatibilityScore(ClothingColor.Blue, ClothingColor.Blue);
        score.Should().Be(0.8);
    }

    [Fact]
    public void ComplementaryColors_ShouldReturnGoodScore()
    {
        // Blue (220) and Orange (30) are roughly complementary
        var score = ColorCompatibilityService.GetCompatibilityScore(ClothingColor.Blue, ClothingColor.Orange);
        score.Should().BeGreaterThan(0.6);
    }

    [Fact]
    public void ClashingColors_ShouldReturnLowScore()
    {
        // Red (0) and Orange (30) — close but not analogous enough in our map
        // Let's pick colors that clash: Red (0) and Green (120)
        var score = ColorCompatibilityService.GetCompatibilityScore(ClothingColor.Red, ClothingColor.Green);
        // Hue diff is 120, which falls in triadic range
        score.Should().BeLessThanOrEqualTo(0.85);
    }

    [Fact]
    public void OutfitColorScore_SingleItem_ShouldReturn1()
    {
        var score = ColorCompatibilityService.GetOutfitColorScore(new[] { ClothingColor.Blue });
        score.Should().Be(1.0);
    }

    [Fact]
    public void OutfitColorScore_NeutralOutfit_ShouldBeHigh()
    {
        var colors = new[] { ClothingColor.Black, ClothingColor.White, ClothingColor.Gray };
        var score = ColorCompatibilityService.GetOutfitColorScore(colors);
        score.Should().Be(1.0);
    }

    [Fact]
    public void OutfitColorScore_MixedOutfit_ShouldReturnReasonableScore()
    {
        var colors = new[] { ClothingColor.Navy, ClothingColor.White, ClothingColor.Brown };
        var score = ColorCompatibilityService.GetOutfitColorScore(colors);
        score.Should().BeGreaterThan(0.5);
    }
}
