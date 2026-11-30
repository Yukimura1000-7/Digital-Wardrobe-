using FluentValidation;

namespace SmartWardrobe.Application.Features.Profile.Commands.UpdateProfile;

public class UpdateProfileCommandValidator : AbstractValidator<UpdateProfileCommand>
{
    public UpdateProfileCommandValidator()
    {
        RuleFor(x => x.Profile).NotNull();

        RuleFor(x => x.Profile.FirstName)
            .NotEmpty().WithMessage("First name cannot be empty.")
            .MaximumLength(100)
            .When(x => x.Profile.FirstName != null);

        RuleFor(x => x.Profile.LastName)
            .NotEmpty().WithMessage("Last name cannot be empty.")
            .MaximumLength(100)
            .When(x => x.Profile.LastName != null);

        RuleFor(x => x.Profile.City)
            .MaximumLength(100)
            .When(x => x.Profile.City != null);
    }
}
