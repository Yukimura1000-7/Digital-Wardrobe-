using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.DTOs;

public class ClothingPhotoAnalysisDto
{
    public ClothingCategory? Category { get; set; }
    public ClothingColor? Color { get; set; }
    public ClothingStyle? Style { get; set; }
    public ClothingPattern? Pattern { get; set; }
    public ClothingMaterial? Material { get; set; }
    public Season? Season { get; set; }

    /// <summary>Detected item noun, e.g. "shirt", "sneakers", "dress".</summary>
    public string? ItemType { get; set; }

    public double Confidence { get; set; }
    public bool Recognized { get; set; }
    public List<string> Tags { get; set; } = new();
}
