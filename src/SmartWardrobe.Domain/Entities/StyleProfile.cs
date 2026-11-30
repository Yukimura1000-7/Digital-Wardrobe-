using SmartWardrobe.Domain.Common;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Domain.Entities;

public class StyleProfile : BaseEntity
{
    public List<ClothingStyle> PreferredStyles { get; set; } = new();
    public List<ClothingColor> PreferredColors { get; set; } = new();
    public List<string> Sizes { get; set; } = new();
    public Mood DefaultMood { get; set; }
    public bool PreferComfort { get; set; }
    public bool AvoidRepetition { get; set; } = true;

    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
}
