using MediatR;
using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.Application.Features.Weather.Queries.GetCurrentWeather;

public record GetCurrentWeatherQuery(string City) : IRequest<WeatherSnapshot?>;
