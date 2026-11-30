using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class OutfitConfiguration : IEntityTypeConfiguration<Outfit>
{
    public void Configure(EntityTypeBuilder<Outfit> builder)
    {
        builder.HasKey(o => o.Id);

        builder.Property(o => o.Name).HasMaxLength(200);
        builder.Property(o => o.WeatherInfo).HasMaxLength(500);

        builder.HasIndex(o => o.UserId);

        builder.HasOne(o => o.User)
            .WithMany(u => u.Outfits)
            .HasForeignKey(o => o.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
