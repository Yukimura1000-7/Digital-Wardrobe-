using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartWardrobe.Application.Features.Weather.Queries.GetCurrentWeather;

namespace SmartWardrobe.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Authorize]
public class WeatherController : ControllerBase
{
    private readonly IMediator _mediator;

    public WeatherController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpGet("{city}")]
    public async Task<IActionResult> GetCurrentWeather(string city)
    {
        var result = await _mediator.Send(new GetCurrentWeatherQuery(city));
        if (result == null) return NotFound(new { Error = $"Could not fetch weather for '{city}'." });
        return Ok(result);
    }
}
