namespace SmartWardrobe.Application.Marketplace;

public interface IMarketplaceProvider
{
    string ProviderName { get; }
    Task<List<MarketplaceProduct>> SearchProductsAsync(string query, CancellationToken cancellationToken = default);
    Task<MarketplaceProduct?> GetProductDetailsAsync(string productId, CancellationToken cancellationToken = default);
    Task<string?> GetAffiliateLinkAsync(string productId, CancellationToken cancellationToken = default);
}

public class MarketplaceProduct
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Brand { get; set; }
    public decimal Price { get; set; }
    public string? Currency { get; set; }
    public string? ImageUrl { get; set; }
    public string? ProductUrl { get; set; }
    public string Provider { get; set; } = string.Empty;
}
