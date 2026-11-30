using MediatR;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.Application.Features.Weather.Queries.GetCurrentWeather;

public class GetCurrentWeatherQueryHandler : IRequestHandler<GetCurrentWeatherQuery, WeatherSnapshot?>
{
    private readonly IWeatherService _weatherService;

    public GetCurrentWeatherQueryHandler(IWeatherService weatherService)
    {
        _weatherService = weatherService;
    }

    public async Task<WeatherSnapshot?> Handle(GetCurrentWeatherQuery request, CancellationToken cancellationToken)
    {
        return await _weatherService.GetCurrentWeatherAsync(request.City, cancellationToken);
    }
}
