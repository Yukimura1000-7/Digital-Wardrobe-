using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class StyleProfileConfiguration : IEntityTypeConfiguration<StyleProfile>
{
    public void Configure(EntityTypeBuilder<StyleProfile> builder)
    {
        builder.HasKey(sp => sp.Id);

        builder.Property(sp => sp.DefaultMood).HasConversion<string>().HasMaxLength(50);
        builder.Property(sp => sp.PreferredStyles).HasColumnType("jsonb");
        builder.Property(sp => sp.PreferredColors).HasColumnType("jsonb");
        builder.Property(sp => sp.Sizes).HasColumnType("jsonb");

        builder.HasIndex(sp => sp.UserId).IsUnique();
    }
}
