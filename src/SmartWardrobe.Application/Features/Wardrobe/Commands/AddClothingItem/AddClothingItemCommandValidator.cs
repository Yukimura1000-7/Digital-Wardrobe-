using FluentValidation;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.AddClothingItem;

public class AddClothingItemCommandValidator : AbstractValidator<AddClothingItemCommand>
{
    public AddClothingItemCommandValidator()
    {
        RuleFor(x => x.Item).NotNull();

        RuleFor(x => x.Item.Name)
            .NotEmpty().WithMessage("Name is required.")
            .MaximumLength(200);

        RuleFor(x => x.Item.Brand)
            .MaximumLength(100);

        RuleFor(x => x.Item.Category)
            .IsInEnum().WithMessage("Invalid clothing category.");

        RuleFor(x => x.Item.Season)
            .Must(BeValidSeason).WithMessage("At least one valid season must be selected.");

        RuleFor(x => x.Item.Style)
            .IsInEnum().WithMessage("Invalid clothing style.");

        RuleFor(x => x.Item.Color)
            .IsInEnum().WithMessage("Invalid clothing color.");

        RuleFor(x => x.Item.Pattern)
            .IsInEnum().WithMessage("Invalid clothing pattern.");

        RuleFor(x => x.Item.Material)
            .IsInEnum().WithMessage("Invalid clothing material.");

        RuleFor(x => x.Item.Notes)
            .MaximumLength(1000);

        RuleFor(x => x.Item.Tags)
            .NotNull()
            .Must(tags => tags == null || tags.Count <= 20).WithMessage("No more than 20 tags are allowed.");

        RuleForEach(x => x.Item.Tags)
            .NotEmpty().WithMessage("Tags cannot be empty.")
            .MaximumLength(50)
            .When(x => x.Item.Tags != null);
    }

    private static bool BeValidSeason(Season season)
    {
        return season != Season.None && (season & ~Season.AllYear) == 0;
    }
}
