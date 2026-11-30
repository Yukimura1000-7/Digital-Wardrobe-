using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class OutfitItemConfiguration : IEntityTypeConfiguration<OutfitItem>
{
    public void Configure(EntityTypeBuilder<OutfitItem> builder)
    {
        builder.HasKey(oi => new { oi.OutfitId, oi.ClothingItemId });

        builder.HasOne(oi => oi.Outfit)
            .WithMany(o => o.OutfitItems)
            .HasForeignKey(oi => oi.OutfitId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(oi => oi.ClothingItem)
            .WithMany(ci => ci.OutfitItems)
            .HasForeignKey(oi => oi.ClothingItemId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
