using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Profile.DTOs;

namespace SmartWardrobe.Application.Features.Profile.Commands.UpdateStyleProfile;

public record UpdateStyleProfileCommand(UpdateStyleProfileDto StyleProfile) : IRequest<Result<StyleProfileDto>>;
