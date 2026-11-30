using MediatR;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Auth.Commands.RequestPasswordReset;

public class RequestPasswordResetCommand : IRequest<Result<string>>
{
    public string Email { get; set; } = string.Empty;
}

