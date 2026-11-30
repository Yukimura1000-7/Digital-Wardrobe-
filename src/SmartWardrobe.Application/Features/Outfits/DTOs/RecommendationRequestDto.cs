using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Outfits.DTOs;

public class RecommendationRequestDto
{
    public Mood? Mood { get; set; }
    public string? City { get; set; }
    public int Count { get; set; } = 5;
}
