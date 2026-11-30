using MediatR;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Auth.DTOs;

namespace SmartWardrobe.Application.Features.Auth.Commands.Register;

public record RegisterCommand(
    string Email,
    string Password,
    string FirstName,
    string LastName,
    string? City) : IRequest<Result<AuthResponse>>;
