using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using SmartWardrobe.Application.Common.Interfaces;

namespace SmartWardrobe.Infrastructure.Services;

public class CurrentUserService : ICurrentUserService
{
    private readonly IHttpContextAccessor _httpContextAccessor;

    public CurrentUserService(IHttpContextAccessor httpContextAccessor)
    {
        _httpContextAccessor = httpContextAccessor;
    }

    public Guid? UserId
    {
        get
        {
            var user = _httpContextAccessor.HttpContext?.User;
            // JwtBearer maps "sub" to ClaimTypes.NameIdentifier by default, but keep the
            // raw claim as a fallback so this keeps working if claim mapping is disabled.
            var userId = user?.FindFirstValue(ClaimTypes.NameIdentifier)
                         ?? user?.FindFirstValue("sub");

            return Guid.TryParse(userId, out var id) ? id : null;
        }
    }

    public bool IsAuthenticated =>
        _httpContextAccessor.HttpContext?.User?.Identity?.IsAuthenticated ?? false;
}
