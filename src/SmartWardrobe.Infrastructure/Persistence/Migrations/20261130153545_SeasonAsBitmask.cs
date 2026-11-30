using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace SmartWardrobe.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class SeasonAsBitmask : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Season is a [Flags] enum. Storing it as text made EF translate
            // `HasFlag(...)` to `"Season" & 'Winter'`, which PostgreSQL cannot execute.
            // Convert the existing names to their bitmask before changing the type.
            migrationBuilder.Sql(
                """
                ALTER TABLE "ClothingItems"
                    ALTER COLUMN "Season" TYPE integer
                    USING (
                        CASE
                            WHEN "Season" = 'AllYear' THEN 15
                            WHEN "Season" IS NULL OR "Season" = '' OR "Season" = 'None' THEN 0
                            ELSE
                                (CASE WHEN "Season" LIKE '%Spring%' THEN 1 ELSE 0 END) |
                                (CASE WHEN "Season" LIKE '%Summer%' THEN 2 ELSE 0 END) |
                                (CASE WHEN "Season" LIKE '%Autumn%' THEN 4 ELSE 0 END) |
                                (CASE WHEN "Season" LIKE '%Winter%' THEN 8 ELSE 0 END)
                        END
                    );
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(
                """
                ALTER TABLE "ClothingItems"
                    ALTER COLUMN "Season" TYPE character varying(100)
                    USING (
                        CASE
                            WHEN "Season" = 15 THEN 'AllYear'
                            WHEN "Season" = 0 THEN 'None'
                            ELSE trim(both ', ' from concat_ws(', ',
                                CASE WHEN "Season" & 1 = 1 THEN 'Spring' END,
                                CASE WHEN "Season" & 2 = 2 THEN 'Summer' END,
                                CASE WHEN "Season" & 4 = 4 THEN 'Autumn' END,
                                CASE WHEN "Season" & 8 = 8 THEN 'Winter' END))
                        END
                    );
                """);
        }
    }
}
