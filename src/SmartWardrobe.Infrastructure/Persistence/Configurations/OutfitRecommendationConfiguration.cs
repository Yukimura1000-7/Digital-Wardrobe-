using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class OutfitRecommendationConfiguration : IEntityTypeConfiguration<OutfitRecommendation>
{
    public void Configure(EntityTypeBuilder<OutfitRecommendation> builder)
    {
        builder.HasKey(or => or.Id);

        builder.Property(or => or.Mood).HasConversion<string>().HasMaxLength(50);
        builder.Property(or => or.WeatherInfo).HasMaxLength(500);
        builder.Property(or => or.ClothingItemIds).HasColumnType("jsonb");

        builder.HasIndex(or => or.UserId);

        builder.HasOne(or => or.User)
            .WithMany()
            .HasForeignKey(or => or.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
