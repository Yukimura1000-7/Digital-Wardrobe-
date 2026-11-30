using MediatR;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Auth.Commands.ConfirmPasswordReset;

public class ConfirmPasswordResetCommandHandler : IRequestHandler<ConfirmPasswordResetCommand, Result<bool>>
{
    private readonly IApplicationDbContext _context;
    private readonly ICacheService _cache;

    public ConfirmPasswordResetCommandHandler(IApplicationDbContext context, ICacheService cache)
    {
        _context = context;
        _cache = cache;
    }

    public async Task<Result<bool>> Handle(ConfirmPasswordResetCommand request, CancellationToken cancellationToken)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var cacheKey = $"pwd-reset:{email}";
        var expectedCode = await _cache.GetAsync<string>(cacheKey, cancellationToken);
        var user = await _context.Users
            .FirstOrDefaultAsync(u => u.Email.Trim().ToLower() == email, cancellationToken);

        // Return the same error for an unknown email and for a bad/expired code,
        // otherwise this endpoint can be used to enumerate registered accounts.
        if (string.IsNullOrEmpty(expectedCode) ||
            !string.Equals(expectedCode, request.Code.Trim(), StringComparison.Ordinal) ||
            user == null)
            return Result<bool>.Failure("Invalid or expired reset code.");

        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);
        user.UpdatedAt = DateTime.UtcNow;

        var refreshTokens = await _context.RefreshTokens
            .Where(t => t.UserId == user.Id)
            .ToListAsync(cancellationToken);
        _context.RefreshTokens.RemoveRange(refreshTokens);

        await _context.SaveChangesAsync(cancellationToken);
        await _cache.RemoveAsync(cacheKey, cancellationToken);

        return Result<bool>.Success(true);
    }
}

