using SmartWardrobe.Domain.Common;

namespace SmartWardrobe.Domain.Entities;

public class Outfit : BaseEntity
{
    public string? Name { get; set; }
    public double Score { get; set; }
    public bool IsLiked { get; set; }
    public bool IsDisliked { get; set; }
    public DateTime? WornAt { get; set; }
    public string? WeatherInfo { get; set; }

    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
    public ICollection<OutfitItem> OutfitItems { get; set; } = new List<OutfitItem>();
}
