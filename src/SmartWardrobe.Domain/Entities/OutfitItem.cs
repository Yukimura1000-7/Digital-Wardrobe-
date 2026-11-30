namespace SmartWardrobe.Domain.Entities;

public class OutfitItem
{
    public Guid OutfitId { get; set; }
    public Outfit Outfit { get; set; } = null!;

    public Guid ClothingItemId { get; set; }
    public ClothingItem ClothingItem { get; set; } = null!;
}
