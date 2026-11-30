using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class ClothingItemConfiguration : IEntityTypeConfiguration<ClothingItem>
{
    public void Configure(EntityTypeBuilder<ClothingItem> builder)
    {
        builder.HasKey(ci => ci.Id);

        builder.Property(ci => ci.Name).IsRequired().HasMaxLength(200);
        builder.Property(ci => ci.Brand).HasMaxLength(100);
        builder.Property(ci => ci.ImageUrl).HasMaxLength(500);
        builder.Property(ci => ci.Notes).HasMaxLength(1000);

        builder.Property(ci => ci.Category).HasConversion<string>().HasMaxLength(50);
        builder.Property(ci => ci.Style).HasConversion<string>().HasMaxLength(50);
        builder.Property(ci => ci.Color).HasConversion<string>().HasMaxLength(50);
        builder.Property(ci => ci.Pattern).HasConversion<string>().HasMaxLength(50);
        builder.Property(ci => ci.Material).HasConversion<string>().HasMaxLength(50);

        builder.Property(ci => ci.Tags).HasColumnType("jsonb");

        builder.HasIndex(ci => ci.UserId);
        builder.HasIndex(ci => ci.Category);

        builder.HasOne(ci => ci.User)
            .WithMany(u => u.ClothingItems)
            .HasForeignKey(ci => ci.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
