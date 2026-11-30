namespace SmartWardrobe.Application.Marketplace;

public interface IMarketplaceAggregator
{
    void RegisterProvider(IMarketplaceProvider provider);
    Task<List<MarketplaceProduct>> SearchAllAsync(string query, CancellationToken cancellationToken = default);
    Task<MarketplaceProduct?> GetProductAsync(string providerName, string productId, CancellationToken cancellationToken = default);
}
