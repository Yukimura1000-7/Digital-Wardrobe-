using MediatR;
using SmartWardrobe.Application.Common.Models;

namespace SmartWardrobe.Application.Features.Auth.Commands.ConfirmPasswordReset;

public class ConfirmPasswordResetCommand : IRequest<Result<bool>>
{
    public string Email { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}

