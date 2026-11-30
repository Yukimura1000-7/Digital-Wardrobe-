using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Profile.DTOs;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Features.Profile.Commands.UpdateStyleProfile;

public class UpdateStyleProfileCommandHandler : IRequestHandler<UpdateStyleProfileCommand, Result<StyleProfileDto>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public UpdateStyleProfileCommandHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<Result<StyleProfileDto>> Handle(UpdateStyleProfileCommand request, CancellationToken cancellationToken)
    {
        var user = await _context.Users
            .Include(u => u.StyleProfile)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId, cancellationToken);

        if (user == null)
            throw new NotFoundException(nameof(Domain.Entities.User), _currentUser.UserId!);

        var dto = request.StyleProfile;

        if (user.StyleProfile == null)
        {
            user.StyleProfile = new StyleProfile
            {
                Id = Guid.NewGuid(),
                UserId = user.Id,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };
            _context.StyleProfiles.Add(user.StyleProfile);
        }

        user.StyleProfile.PreferredStyles = dto.PreferredStyles ?? new();
        user.StyleProfile.PreferredColors = dto.PreferredColors ?? new();
        user.StyleProfile.Sizes = dto.Sizes ?? new();
        user.StyleProfile.DefaultMood = dto.DefaultMood;
        user.StyleProfile.PreferComfort = dto.PreferComfort;
        user.StyleProfile.AvoidRepetition = dto.AvoidRepetition;
        user.StyleProfile.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync(cancellationToken);

        return Result<StyleProfileDto>.Success(user.StyleProfile.ToStyleProfileDto());
    }
}
