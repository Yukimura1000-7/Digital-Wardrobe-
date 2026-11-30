using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Application.Common.Interfaces;

public interface IApplicationDbContext
{
    DbSet<User> Users { get; }
    DbSet<RefreshToken> RefreshTokens { get; }
    DbSet<ClothingItem> ClothingItems { get; }
    DbSet<Outfit> Outfits { get; }
    DbSet<OutfitItem> OutfitItems { get; }
    DbSet<OutfitRecommendation> OutfitRecommendations { get; }
    DbSet<StyleProfile> StyleProfiles { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
}
