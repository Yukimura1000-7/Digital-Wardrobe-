using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Profile.DTOs;

namespace SmartWardrobe.Application.Features.Profile.Queries.GetProfile;

public class GetProfileQueryHandler : IRequestHandler<GetProfileQuery, ProfileDto>
{
    private readonly IApplicationDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public GetProfileQueryHandler(IApplicationDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<ProfileDto> Handle(GetProfileQuery request, CancellationToken cancellationToken)
    {
        var user = await _context.Users
            .Include(u => u.StyleProfile)
            .FirstOrDefaultAsync(u => u.Id == _currentUser.UserId, cancellationToken);

        if (user == null)
            throw new NotFoundException(nameof(Domain.Entities.User), _currentUser.UserId!);

        return user.ToProfileDto();
    }
}
