using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Profile.DTOs;

namespace SmartWardrobe.Application.Features.Profile.Commands.UpdateProfile;

public record UpdateProfileCommand(UpdateProfileDto Profile) : IRequest<Result<ProfileDto>>;
