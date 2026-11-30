using System.Net;
using System.Net.Http.Json;
using FluentAssertions;
using SmartWardrobe.Application.Features.Auth.Commands.Login;
using SmartWardrobe.Application.Features.Auth.Commands.Register;
using SmartWardrobe.Application.Features.Auth.DTOs;

namespace SmartWardrobe.IntegrationTests;

public class AuthTests : IClassFixture<CustomWebApplicationFactory>
{
    private readonly HttpClient _client;

    public AuthTests(CustomWebApplicationFactory factory)
    {
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task Register_ValidUser_ReturnsTokens()
    {
        var command = new RegisterCommand("test@example.com", "Password1", "John", "Doe", "Moscow");
        var response = await _client.PostAsJsonAsync("/api/v1/auth/register", command);

        response.StatusCode.Should().Be(HttpStatusCode.OK);
        var auth = await response.Content.ReadFromJsonAsync<AuthResponse>();
        auth.Should().NotBeNull();
        auth!.AccessToken.Should().NotBeNullOrEmpty();
        auth.RefreshToken.Should().NotBeNullOrEmpty();
        auth.User.Email.Should().Be("test@example.com");
    }

    [Fact]
    public async Task Register_DuplicateEmail_ReturnsBadRequest()
    {
        var command = new RegisterCommand("duplicate@example.com", "Password1", "Jane", "Doe", null);
        await _client.PostAsJsonAsync("/api/v1/auth/register", command);

        var response = await _client.PostAsJsonAsync("/api/v1/auth/register", command);
        response.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }

    [Fact]
    public async Task Login_ValidCredentials_ReturnsTokens()
    {
        var registerCmd = new RegisterCommand("login@example.com", "Password1", "John", "Doe", null);
        await _client.PostAsJsonAsync("/api/v1/auth/register", registerCmd);

        var loginCmd = new LoginCommand("login@example.com", "Password1");
        var response = await _client.PostAsJsonAsync("/api/v1/auth/login", loginCmd);

        response.StatusCode.Should().Be(HttpStatusCode.OK);
        var auth = await response.Content.ReadFromJsonAsync<AuthResponse>();
        auth.Should().NotBeNull();
        auth!.AccessToken.Should().NotBeNullOrEmpty();
    }

    [Fact]
    public async Task Login_InvalidPassword_ReturnsBadRequest()
    {
        var registerCmd = new RegisterCommand("loginbad@example.com", "Password1", "John", "Doe", null);
        await _client.PostAsJsonAsync("/api/v1/auth/register", registerCmd);

        var loginCmd = new LoginCommand("loginbad@example.com", "WrongPassword1");
        var response = await _client.PostAsJsonAsync("/api/v1/auth/login", loginCmd);

        response.StatusCode.Should().Be(HttpStatusCode.BadRequest);
    }
}
