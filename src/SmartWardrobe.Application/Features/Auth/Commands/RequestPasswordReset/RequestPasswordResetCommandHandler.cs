using System.Globalization;
using System.Security.Cryptography;
using MediatR;
using Microsoft.Extensions.Options;
using SmartWardrobe.Application.Common.Configuration;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Auth.Commands.RequestPasswordReset;

public class RequestPasswordResetCommandHandler : IRequestHandler<RequestPasswordResetCommand, Result<string>>
{
    private readonly ICacheService _cache;
    private readonly PasswordResetSettings _settings;

    public RequestPasswordResetCommandHandler(ICacheService cache, IOptions<PasswordResetSettings> settings)
    {
        _cache = cache;
        _settings = settings.Value;
    }

    public async Task<Result<string>> Handle(RequestPasswordResetCommand request, CancellationToken cancellationToken)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var code = RandomNumberGenerator.GetInt32(100000, 1000000)
            .ToString(CultureInfo.InvariantCulture);

        // The code is generated even for unknown emails so that the response cannot be
        // used to find out whether an account exists. If the email is unknown, the code
        // simply cannot be confirmed later.
        await _cache.SetAsync(
            key: $"pwd-reset:{email}",
            value: code,
            expiration: TimeSpan.FromMinutes(10),
            cancellationToken: cancellationToken);

        // Email delivery is not implemented yet. The code is returned only when the
        // demo switch is explicitly enabled; otherwise the caller learns nothing beyond
        // the fact that the request was accepted.
        return Result<string>.Success(_settings.ReturnCodeInResponse ? code : string.Empty);
    }
}

