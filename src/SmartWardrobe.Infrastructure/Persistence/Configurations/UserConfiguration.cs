using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartWardrobe.Domain.Entities;

namespace SmartWardrobe.Infrastructure.Persistence.Configurations;

public class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> builder)
    {
        builder.HasKey(u => u.Id);

        builder.Property(u => u.Email).IsRequired().HasMaxLength(256);
        builder.Property(u => u.PasswordHash).IsRequired();
        builder.Property(u => u.FirstName).IsRequired().HasMaxLength(100);
        builder.Property(u => u.LastName).IsRequired().HasMaxLength(100);
        builder.Property(u => u.AvatarUrl).HasMaxLength(500);
        builder.Property(u => u.City).HasMaxLength(100);

        builder.HasIndex(u => u.Email).IsUnique();

        builder.HasOne(u => u.StyleProfile)
            .WithOne(sp => sp.User)
            .HasForeignKey<StyleProfile>(sp => sp.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
