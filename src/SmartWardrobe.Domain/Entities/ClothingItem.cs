using SmartWardrobe.Domain.Common;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Domain.Entities;

public class ClothingItem : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? Brand { get; set; }
    public ClothingCategory Category { get; set; }
    public Season Season { get; set; }
    public ClothingStyle Style { get; set; }
    public ClothingColor Color { get; set; }
    public ClothingPattern Pattern { get; set; }
    public ClothingMaterial Material { get; set; }
    public string? ImageUrl { get; set; }
    public string? Notes { get; set; }
    public bool IsFavorite { get; set; }
    public List<string> Tags { get; set; } = new();
    public DateTime? LastWornAt { get; set; }
    public int WearCount { get; set; }

    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
    public ICollection<OutfitItem> OutfitItems { get; set; } = new List<OutfitItem>();
}
