using MediatR;
using SmartWardrobe.Application.Common.Mappings;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Auth.DTOs;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Features.Auth.Commands.Register;

public class RegisterCommandHandler : IRequestHandler<RegisterCommand, Result<AuthResponse>>
{
    private readonly IApplicationDbContext _context;
    private readonly ITokenService _tokenService;

    public RegisterCommandHandler(IApplicationDbContext context, ITokenService tokenService)
    {
        _context = context;
        _tokenService = tokenService;
    }

    public async Task<Result<AuthResponse>> Handle(RegisterCommand request, CancellationToken cancellationToken)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var existingUser = await _context.Users
            .AnyAsync(u => u.Email.Trim().ToLower() == email, cancellationToken);

        if (existingUser)
            return Result<AuthResponse>.Failure("A user with this email already exists.");

        var user = new User
        {
            Id = Guid.NewGuid(),
            Email = email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
            FirstName = request.FirstName.Trim(),
            LastName = request.LastName.Trim(),
            City = string.IsNullOrWhiteSpace(request.City) ? null : request.City.Trim(),
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        };

        _context.Users.Add(user);

        var refreshToken = _tokenService.GenerateRefreshToken();
        refreshToken.UserId = user.Id;
        _context.RefreshTokens.Add(refreshToken);

        try
        {
            await _context.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException)
        {
            // Handles the race where the same email is registered twice at once.
            return Result<AuthResponse>.Failure("A user with this email already exists.");
        }

        var accessToken = _tokenService.GenerateAccessToken(user);

        return Result<AuthResponse>.Success(new AuthResponse
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken.Token,
            ExpiresAt = _tokenService.GetAccessTokenExpiration(),
            User = user.ToUserDto()
        });
    }
}
