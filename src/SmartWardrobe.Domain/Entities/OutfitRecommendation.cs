using SmartWardrobe.Domain.Common;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Domain.Entities;

public class OutfitRecommendation : BaseEntity
{
    public Guid UserId { get; set; }
    public double Score { get; set; }
    public Mood Mood { get; set; }
    public string? WeatherInfo { get; set; }
    public List<Guid> ClothingItemIds { get; set; } = new();
    public bool IsAccepted { get; set; }

    public User User { get; set; } = null!;
}
