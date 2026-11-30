using MediatR;
using SmartWardrobe.Application.Features.Profile.DTOs;

namespace SmartWardrobe.Application.Features.Profile.Queries.GetProfile;

public record GetProfileQuery : IRequest<ProfileDto>;
