namespace SmartWardrobe.Application.Features.Profile.DTOs;

public class ProfileDto
{
    public Guid Id { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public string? City { get; set; }
    public StyleProfileDto? StyleProfile { get; set; }
}
