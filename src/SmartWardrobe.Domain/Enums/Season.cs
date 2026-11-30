namespace SmartWardrobe.Domain.Enums;

[Flags]
public enum Season
{
    None = 0,
    Spring = 1,
    Summer = 2,
    Autumn = 4,
    Winter = 8,
    AllYear = Spring | Summer | Autumn | Winter
}
