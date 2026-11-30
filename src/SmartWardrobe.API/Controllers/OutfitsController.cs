using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartWardrobe.Application.Features.Outfits.Commands.DislikeOutfit;
using SmartWardrobe.Application.Features.Outfits.Commands.LikeOutfit;
using SmartWardrobe.Application.Features.Outfits.DTOs;
using SmartWardrobe.Application.Features.Outfits.Queries.GetOutfitHistory;
using SmartWardrobe.Application.Features.Outfits.Queries.GetRecommendations;

namespace SmartWardrobe.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Authorize]
public class OutfitsController : ControllerBase
{
    private readonly IMediator _mediator;

    public OutfitsController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpPost("recommend")]
    public async Task<IActionResult> GetRecommendations([FromBody] RecommendationRequestDto request)
    {
        var result = await _mediator.Send(new GetRecommendationsQuery(request));
        return Ok(result);
    }

    [HttpGet("history")]
    public async Task<IActionResult> GetHistory([FromQuery] int pageNumber = 1, [FromQuery] int pageSize = 20)
    {
        var result = await _mediator.Send(new GetOutfitHistoryQuery(pageNumber, pageSize));
        return Ok(result);
    }

    [HttpPost("{id:guid}/like")]
    public async Task<IActionResult> LikeOutfit(Guid id)
    {
        var result = await _mediator.Send(new LikeOutfitCommand(id));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok();
    }

    [HttpPost("{id:guid}/dislike")]
    public async Task<IActionResult> DislikeOutfit(Guid id)
    {
        var result = await _mediator.Send(new DislikeOutfitCommand(id));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok();
    }
}
