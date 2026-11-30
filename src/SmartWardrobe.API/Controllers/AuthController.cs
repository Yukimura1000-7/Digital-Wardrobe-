using MediatR;
using Microsoft.AspNetCore.Mvc;
using SmartWardrobe.Application.Features.Auth.Commands.Login;
using SmartWardrobe.Application.Features.Auth.Commands.ConfirmPasswordReset;
using SmartWardrobe.Application.Features.Auth.Commands.RefreshToken;
using SmartWardrobe.Application.Features.Auth.Commands.RequestPasswordReset;
using SmartWardrobe.Application.Features.Auth.Commands.Register;

namespace SmartWardrobe.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IMediator _mediator;

    public AuthController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterCommand command)
    {
        var result = await _mediator.Send(command);
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginCommand command)
    {
        var result = await _mediator.Send(command);
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }

    [HttpPost("refresh")]
    public async Task<IActionResult> RefreshToken([FromBody] RefreshTokenCommand command)
    {
        var result = await _mediator.Send(command);
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }

    [HttpPost("password-reset/request")]
    public async Task<IActionResult> RequestPasswordReset([FromBody] RequestPasswordResetCommand command)
    {
        var result = await _mediator.Send(command);
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(new { Code = result.Value, Message = "If the account exists, a reset code has been sent." });
    }

    [HttpPost("password-reset/confirm")]
    public async Task<IActionResult> ConfirmPasswordReset([FromBody] ConfirmPasswordResetCommand command)
    {
        var result = await _mediator.Send(command);
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(new { Message = "Password reset completed." });
    }
}
