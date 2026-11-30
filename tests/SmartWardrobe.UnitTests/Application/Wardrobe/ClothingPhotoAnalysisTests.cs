using FluentAssertions;
using SmartWardrobe.Application.Features.Wardrobe.Services;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.UnitTests.Application.Wardrobe;

public class ClothingPhotoAnalysisTests
{
    [Fact]
    public void Map_KnownFashionTags_ReturnsUsefulSuggestions()
    {
        var tags = new List<DetectedTag>
        {
            new("shirt", 0.91),
            new("black", 0.78),
            new("casual", 0.73),
            new("cotton", 0.61),
            new("print", 0.52),
            new("fashion", 0.9),
            new("background", 0.8)
        };

        var result = XimilarTagMapper.Map(tags, "grey");

        result.Recognized.Should().BeTrue();
        result.Category.Should().Be(ClothingCategory.Top);
        result.Color.Should().Be(ClothingColor.Black);
        result.Style.Should().Be(ClothingStyle.Casual);
        result.Material.Should().Be(ClothingMaterial.Cotton);
        result.Pattern.Should().Be(ClothingPattern.Graphic);
        result.ItemType.Should().Be("shirt");
        result.Confidence.Should().BeGreaterThan(0.8);
        result.Tags.Should().Contain("shirt");
        result.Tags.Should().NotContain("fashion");
    }

    [Fact]
    public void Map_WithoutColorTag_UsesDominantColor()
    {
        var tags = new List<DetectedTag> { new("sneakers", 0.86) };

        var result = XimilarTagMapper.Map(tags, "navy");

        result.Category.Should().Be(ClothingCategory.Shoes);
        result.Color.Should().Be(ClothingColor.Navy);
        result.ItemType.Should().Be("sneakers");
    }

    [Fact]
    public void Map_AccessoryTags_AreClassifiedAsAccessories()
    {
        var tags = new List<DetectedTag>
        {
            new("handbag", 0.9),
            new("leather", 0.7),
            new("brown", 0.65)
        };

        var result = XimilarTagMapper.Map(tags, null);

        result.Category.Should().Be(ClothingCategory.Accessories);
        result.Material.Should().Be(ClothingMaterial.Leather);
        result.Color.Should().Be(ClothingColor.Brown);
    }

    [Fact]
    public void Map_OnlyNoiseTags_IsNotRecognized()
    {
        var tags = new List<DetectedTag>
        {
            new("background", 0.9),
            new("studio", 0.8),
            new("fashion", 0.7)
        };

        var result = XimilarTagMapper.Map(tags, null);

        result.Recognized.Should().BeFalse();
        result.Category.Should().BeNull();
        result.Color.Should().BeNull();
    }
}
