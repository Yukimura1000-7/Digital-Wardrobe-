using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartWardrobe.Application.Features.Wardrobe.Commands.AddClothingItem;
using SmartWardrobe.Application.Features.Wardrobe.Commands.DeleteClothingItem;
using SmartWardrobe.Application.Features.Wardrobe.Commands.UpdateClothingItem;
using SmartWardrobe.Application.Features.Wardrobe.Commands.UploadItemPhoto;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Application.Features.Wardrobe.Queries.AnalyzeClothingPhoto;
using SmartWardrobe.Application.Features.Wardrobe.Queries.GetClothingItem;
using SmartWardrobe.Application.Features.Wardrobe.Queries.GetWardrobe;

namespace SmartWardrobe.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Authorize]
public class WardrobeController : ControllerBase
{
    private static readonly HashSet<string> AllowedImageExtensions =
        [".jpg", ".jpeg", ".png", ".webp"];

    private readonly IMediator _mediator;

    public WardrobeController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpGet]
    public async Task<IActionResult> GetWardrobe([FromQuery] WardrobeFilterDto filter)
    {
        var result = await _mediator.Send(new GetWardrobeQuery(filter));
        return Ok(result);
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> GetItem(Guid id)
    {
        var result = await _mediator.Send(new GetClothingItemQuery(id));
        return Ok(result);
    }

    [HttpPost]
    public async Task<IActionResult> AddItem([FromBody] CreateClothingItemDto dto)
    {
        var result = await _mediator.Send(new AddClothingItemCommand(dto));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return CreatedAtAction(nameof(GetItem), new { id = result.Value!.Id }, result.Value);
    }

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> UpdateItem(Guid id, [FromBody] UpdateClothingItemDto dto)
    {
        var result = await _mediator.Send(new UpdateClothingItemCommand(id, dto));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> DeleteItem(Guid id)
    {
        var result = await _mediator.Send(new DeleteClothingItemCommand(id));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return NoContent();
    }

    [HttpPost("analyze-photo")]
    [RequestSizeLimit(12 * 1024 * 1024)]
    public async Task<IActionResult> AnalyzePhoto([FromForm] IFormFile? file)
    {
        if (file is null || file.Length == 0)
            return BadRequest(new { Error = "File is empty." });

        if (file.Length > 10 * 1024 * 1024)
            return BadRequest(new { Error = "File is too large. Maximum size is 10 MB." });

        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        if (!AllowedImageExtensions.Contains(extension))
            return BadRequest(new { Error = "Unsupported file type. Allowed types: .jpg, .jpeg, .png, .webp." });

        using var stream = file.OpenReadStream();
        var result = await _mediator.Send(new AnalyzeClothingPhotoQuery(stream, file.ContentType));

        return Ok(result ?? new ClothingPhotoAnalysisDto
        {
            Recognized = false,
            Tags = new List<string>()
        });
    }

    [HttpPost("{id:guid}/photo")]
    public async Task<IActionResult> UploadPhoto(Guid id, [FromForm] IFormFile? file)
    {
        if (file is null || file.Length == 0) return BadRequest(new { Error = "File is empty." });

        using var stream = file.OpenReadStream();
        var result = await _mediator.Send(new UploadItemPhotoCommand(id, stream, file.FileName));
        if (!result.IsSuccess) return BadRequest(new { result.Error });
        return Ok(result.Value);
    }
}
