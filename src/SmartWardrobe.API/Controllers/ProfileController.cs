using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartWardrobe.Application.Features.Profile.Commands.UpdateProfile;
using SmartWardrobe.Application.Features.Profile.Commands.UpdateStyleProfile;
using SmartWardrobe.Application.Features.Profile.DTOs;
using SmartWardrobe.Application.Features.Profile.Queries.GetProfile;

namespace SmartWardrobe.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Authorize]
public class ProfileController : ControllerBase
{
    private readonly IMediator _mediator;

    public ProfileController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpGet]
    public async Task<IActionResult> GetProfile()
    {
        var result = await _mediator.Send(new GetProfileQuery());
        return Ok(result);
    }

    [HttpPut]
    public async Task<IActionResult> UpdateProfile([FromBody] UpdateProfileDto dto)
    {
        var result = await _mediator.Send(new UpdateProfileCommand(dto));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }

    [HttpPut("style")]
    public async Task<IActionResult> UpdateStyleProfile([FromBody] UpdateStyleProfileDto dto)
    {
        var result = await _mediator.Send(new UpdateStyleProfileCommand(dto));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }
}
