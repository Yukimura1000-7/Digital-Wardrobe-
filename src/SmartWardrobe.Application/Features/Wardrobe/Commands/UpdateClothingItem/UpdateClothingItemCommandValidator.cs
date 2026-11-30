using FluentValidation;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.Commands.UpdateClothingItem;

public class UpdateClothingItemCommandValidator : AbstractValidator<UpdateClothingItemCommand>
{
    public UpdateClothingItemCommandValidator()
    {
        RuleFor(x => x.Item).NotNull();

        RuleFor(x => x.Item.Name)
            .NotEmpty().WithMessage("Name cannot be empty.")
            .MaximumLength(200)
            .When(x => x.Item.Name != null);

        RuleFor(x => x.Item.Brand)
            .MaximumLength(100);

        RuleFor(x => x.Item.Category)
            .Must(BeDefined).WithMessage("Invalid clothing category.")
            .When(x => x.Item.Category.HasValue);

        RuleFor(x => x.Item.Season)
            .Must(BeValidSeason).WithMessage("At least one valid season must be selected.")
            .When(x => x.Item.Season.HasValue);

        RuleFor(x => x.Item.Style)
            .Must(BeDefined).WithMessage("Invalid clothing style.")
            .When(x => x.Item.Style.HasValue);

        RuleFor(x => x.Item.Color)
            .Must(BeDefined).WithMessage("Invalid clothing color.")
            .When(x => x.Item.Color.HasValue);

        RuleFor(x => x.Item.Pattern)
            .Must(BeDefined).WithMessage("Invalid clothing pattern.")
            .When(x => x.Item.Pattern.HasValue);

        RuleFor(x => x.Item.Material)
            .Must(BeDefined).WithMessage("Invalid clothing material.")
            .When(x => x.Item.Material.HasValue);

        RuleFor(x => x.Item.Notes)
            .MaximumLength(1000);

        RuleFor(x => x.Item.Tags)
            .Must(tags => tags == null || tags.Count <= 20).WithMessage("No more than 20 tags are allowed.")
            .When(x => x.Item.Tags != null);

        RuleForEach(x => x.Item.Tags)
            .NotEmpty().WithMessage("Tags cannot be empty.")
            .MaximumLength(50)
            .When(x => x.Item.Tags != null);
    }

    private static bool BeDefined<TEnum>(TEnum? value) where TEnum : struct, Enum
    {
        return !value.HasValue || Enum.IsDefined(typeof(TEnum), value.Value);
    }

    private static bool BeValidSeason(Season? season)
    {
        return !season.HasValue || (season.Value != Season.None && (season.Value & ~Season.AllYear) == 0);
    }
}
