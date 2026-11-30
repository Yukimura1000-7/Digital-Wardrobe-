using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using FluentAssertions;
using SmartWardrobe.Application.Common.Models;
using SmartWardrobe.Application.Features.Auth.Commands.Register;
using SmartWardrobe.Application.Features.Auth.DTOs;
using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.IntegrationTests;

public class WardrobeTests : IClassFixture<CustomWebApplicationFactory>
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Converters = { new JsonStringEnumConverter() }
    };

    private readonly HttpClient _client;

    public WardrobeTests(CustomWebApplicationFactory factory)
    {
        _client = factory.CreateClient();
    }

    private async Task AuthenticateAsync(string email = "wardrobe@example.com")
    {
        var command = new RegisterCommand(email, "Password1", "John", "Doe", "Moscow");
        var response = await _client.PostAsJsonAsync("/api/v1/auth/register", command);
        var auth = await response.Content.ReadFromJsonAsync<AuthResponse>();
        _client.DefaultRequestHeaders.Authorization =
            new AuthenticationHeaderValue("Bearer", auth!.AccessToken);
    }

    [Fact]
    public async Task AddItem_Authenticated_ReturnsCreated()
    {
        await AuthenticateAsync("add-item@example.com");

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

        var response = await _client.PostAsJsonAsync("/api/v1/wardrobe", dto, JsonOptions);
        response.StatusCode.Should().Be(HttpStatusCode.Created);

        var item = await response.Content.ReadFromJsonAsync<ClothingItemDto>(JsonOptions);
        item.Should().NotBeNull();
        item!.Name.Should().Be("Blue T-Shirt");
    }

    [Fact]
    public async Task GetWardrobe_Unauthenticated_ReturnsUnauthorized()
    {
        var client = _client;
        client.DefaultRequestHeaders.Authorization = null;
        var response = await client.GetAsync("/api/v1/wardrobe");
        response.StatusCode.Should().Be(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task DeleteItem_Authenticated_ReturnsNoContent()
    {
        await AuthenticateAsync("delete-item@example.com");

        var dto = new CreateClothingItemDto
        {
            Name = "Delete Me",
            Category = ClothingCategory.Top,
            Season = Season.AllYear,
            Style = ClothingStyle.Casual,
            Color = ClothingColor.Black,
            Pattern = ClothingPattern.Solid,
            Material = ClothingMaterial.Cotton
        };

        var createResponse = await _client.PostAsJsonAsync("/api/v1/wardrobe", dto, JsonOptions);
        var item = await createResponse.Content.ReadFromJsonAsync<ClothingItemDto>(JsonOptions);

        var deleteResponse = await _client.DeleteAsync($"/api/v1/wardrobe/{item!.Id}");
        deleteResponse.StatusCode.Should().Be(HttpStatusCode.NoContent);
    }
}
