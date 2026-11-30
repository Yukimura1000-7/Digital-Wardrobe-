using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.DTOs;

public class WardrobeFilterDto
{
    public ClothingCategory? Category { get; set; }
    public Season? Season { get; set; }
    public ClothingStyle? Style { get; set; }
    public ClothingColor? Color { get; set; }
    public string? SearchTerm { get; set; }
    public bool? IsFavorite { get; set; }
    public int PageNumber { get; set; } = 1;
    public int PageSize { get; set; } = 20;
}
