using FluentAssertions;
using SmartWardrobe.Application.Features.Auth.Commands.Register;

namespace SmartWardrobe.UnitTests.Application.Auth;

public class RegisterCommandValidatorTests
{
    private readonly RegisterCommandValidator _validator = new();

    [Fact]
    public void ValidCommand_ShouldPass()
    {
        var command = new RegisterCommand("test@example.com", "Password1", "John", "Doe", "Moscow");
        var result = _validator.Validate(command);
        result.IsValid.Should().BeTrue();
    }

    [Fact]
    public void EmptyEmail_ShouldFail()
    {
        var command = new RegisterCommand("", "Password1", "John", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Email");
    }

    [Fact]
    public void InvalidEmail_ShouldFail()
    {
        var command = new RegisterCommand("not-an-email", "Password1", "John", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
    }

    [Fact]
    public void ShortPassword_ShouldFail()
    {
        var command = new RegisterCommand("test@example.com", "Pass1", "John", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "Password");
    }

    [Fact]
    public void PasswordWithoutUppercase_ShouldFail()
    {
        var command = new RegisterCommand("test@example.com", "password1", "John", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
    }

    [Fact]
    public void PasswordWithoutDigit_ShouldFail()
    {
        var command = new RegisterCommand("test@example.com", "Password", "John", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
    }

    [Fact]
    public void EmptyFirstName_ShouldFail()
    {
        var command = new RegisterCommand("test@example.com", "Password1", "", "Doe", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "FirstName");
    }

    [Fact]
    public void EmptyLastName_ShouldFail()
    {
        var command = new RegisterCommand("test@example.com", "Password1", "John", "", null);
        var result = _validator.Validate(command);
        result.IsValid.Should().BeFalse();
        result.Errors.Should().Contain(e => e.PropertyName == "LastName");
    }
}
