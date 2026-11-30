using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.DTOs;

public class UpdateClothingItemDto
{
    public string? Name { get; set; }
    public string? Brand { get; set; }
    public ClothingCategory? Category { get; set; }
    public Season? Season { get; set; }
    public ClothingStyle? Style { get; set; }
    public ClothingColor? Color { get; set; }
    public ClothingPattern? Pattern { get; set; }
    public ClothingMaterial? Material { get; set; }
    public string? Notes { get; set; }
    public bool? IsFavorite { get; set; }
    public List<string>? Tags { get; set; }
}
