using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Common.Interfaces;

public interface ITokenService
{
    string GenerateAccessToken(User user);
    DateTime GetAccessTokenExpiration();
    RefreshToken GenerateRefreshToken();
}
