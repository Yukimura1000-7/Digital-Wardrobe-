using FluentValidation;

namespace SmartWardrobe.Application.Features.Profile.Commands.UpdateStyleProfile;

public class UpdateStyleProfileCommandValidator : AbstractValidator<UpdateStyleProfileCommand>
{
    public UpdateStyleProfileCommandValidator()
    {
        RuleFor(x => x.StyleProfile).NotNull();

        RuleFor(x => x.StyleProfile.PreferredStyles)
            .NotNull()
            .Must(styles => styles.Count <= 20).WithMessage("No more than 20 styles are allowed.");

        RuleForEach(x => x.StyleProfile.PreferredStyles)
            .IsInEnum().WithMessage("Invalid clothing style.")
            .When(x => x.StyleProfile.PreferredStyles != null);

        RuleFor(x => x.StyleProfile.PreferredColors)
            .NotNull()
            .Must(colors => colors.Count <= 30).WithMessage("No more than 30 colors are allowed.");

        RuleForEach(x => x.StyleProfile.PreferredColors)
            .IsInEnum().WithMessage("Invalid clothing color.")
            .When(x => x.StyleProfile.PreferredColors != null);

        RuleFor(x => x.StyleProfile.Sizes)
            .NotNull()
            .Must(sizes => sizes.Count <= 20).WithMessage("No more than 20 sizes are allowed.");

        RuleForEach(x => x.StyleProfile.Sizes)
            .NotEmpty().WithMessage("Sizes cannot be empty.")
            .MaximumLength(50)
            .When(x => x.StyleProfile.Sizes != null);

        RuleFor(x => x.StyleProfile.DefaultMood)
            .IsInEnum().WithMessage("Invalid mood.");
    }
}
