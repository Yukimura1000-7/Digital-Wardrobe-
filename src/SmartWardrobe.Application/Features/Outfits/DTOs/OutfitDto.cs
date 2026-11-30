using SmartWardrobe.Application.Features.Wardrobe.DTOs;

namespace SmartWardrobe.Application.Features.Outfits.DTOs;

public class OutfitDto
{
    public Guid Id { get; set; }
    public string? Name { get; set; }
    public double Score { get; set; }
    public bool IsLiked { get; set; }
    public bool IsDisliked { get; set; }
    public DateTime? WornAt { get; set; }
    public string? WeatherInfo { get; set; }
    public List<ClothingItemDto> Items { get; set; } = new();
    public DateTime CreatedAt { get; set; }
}
