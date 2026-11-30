using FluentAssertions;
using Moq;
using Moq.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Application.Features.Wardrobe.Commands.AddClothingItem;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Domain.Entities;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.UnitTests.Application.Wardrobe;

public class AddClothingItemHandlerTests
{
    private readonly Mock<IApplicationDbContext> _contextMock;
    private readonly Mock<ICurrentUserService> _currentUserMock;

    public AddClothingItemHandlerTests()
    {
        _contextMock = new Mock<IApplicationDbContext>();
        _currentUserMock = new Mock<ICurrentUserService>();

        _currentUserMock.Setup(x => x.UserId).Returns(Guid.NewGuid());
    }

    [Fact]
    public async Task Handle_ValidItem_ShouldReturnSuccess()
    {
        var items = new List<ClothingItem>();
        _contextMock.Setup(x => x.ClothingItems).ReturnsDbSet(items);
        _contextMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>())).ReturnsAsync(1);

        var handler = new AddClothingItemCommandHandler(_contextMock.Object, _currentUserMock.Object);

        var dto = new CreateClothingItemDto
        {
            Name = "Blue T-Shirt",
            Category = ClothingCategory.Top,
            Season = Season.Summer,
            Style = ClothingStyle.Casual,
            Color = ClothingColor.Blue,
            Pattern = ClothingPattern.Solid,
            Material = ClothingMaterial.Cotton
        };

        var result = await handler.Handle(new AddClothingItemCommand(dto), CancellationToken.None);

        result.IsSuccess.Should().BeTrue();
        result.Value.Should().NotBeNull();
        result.Value!.Name.Should().Be("Blue T-Shirt");
        result.Value.Category.Should().Be(ClothingCategory.Top);
    }
}
