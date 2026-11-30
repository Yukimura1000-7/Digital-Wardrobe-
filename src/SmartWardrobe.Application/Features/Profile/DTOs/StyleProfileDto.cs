using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Profile.DTOs;

public class StyleProfileDto
{
    public Guid Id { get; set; }
    public List<ClothingStyle> PreferredStyles { get; set; } = new();
    public List<ClothingColor> PreferredColors { get; set; } = new();
    public List<string> Sizes { get; set; } = new();
    public Mood DefaultMood { get; set; }
    public bool PreferComfort { get; set; }
    public bool AvoidRepetition { get; set; }
}
