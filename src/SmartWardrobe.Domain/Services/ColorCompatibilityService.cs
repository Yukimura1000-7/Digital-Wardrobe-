using SmartWardrobe.Domain.Enums;
using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.Domain.Services;

public static class ColorCompatibilityService
{
    private static readonly Dictionary<ClothingColor, HslColor> ColorMap = new()
    {
        [ClothingColor.Black] = new HslColor(0, 0, 0.05),
        [ClothingColor.White] = new HslColor(0, 0, 0.95),
        [ClothingColor.Gray] = new HslColor(0, 0, 0.5),
        [ClothingColor.Navy] = new HslColor(220, 0.8, 0.2),
        [ClothingColor.Blue] = new HslColor(220, 0.7, 0.5),
        [ClothingColor.LightBlue] = new HslColor(200, 0.6, 0.7),
        [ClothingColor.Red] = new HslColor(0, 0.8, 0.5),
        [ClothingColor.Burgundy] = new HslColor(345, 0.7, 0.3),
        [ClothingColor.Pink] = new HslColor(330, 0.6, 0.7),
        [ClothingColor.Orange] = new HslColor(30, 0.8, 0.5),
        [ClothingColor.Yellow] = new HslColor(50, 0.8, 0.5),
        [ClothingColor.Green] = new HslColor(120, 0.6, 0.4),
        [ClothingColor.Olive] = new HslColor(80, 0.4, 0.35),
        [ClothingColor.Brown] = new HslColor(30, 0.5, 0.3),
        [ClothingColor.Beige] = new HslColor(40, 0.3, 0.75),
        [ClothingColor.Purple] = new HslColor(280, 0.6, 0.4),
        [ClothingColor.Teal] = new HslColor(180, 0.6, 0.4),
        [ClothingColor.Coral] = new HslColor(16, 0.7, 0.6),
        [ClothingColor.Gold] = new HslColor(45, 0.7, 0.5),
        [ClothingColor.Silver] = new HslColor(0, 0.05, 0.7),
        [ClothingColor.Multicolor] = new HslColor(0, 0, 0.5),
    };

    public static double GetCompatibilityScore(ClothingColor color1, ClothingColor color2)
    {
        if (color1 == color2) return 0.8;

        var hsl1 = GetHsl(color1);
        var hsl2 = GetHsl(color2);

        if (hsl1.IsNeutral || hsl2.IsNeutral)
            return 1.0;

        if (color1 == ClothingColor.Multicolor || color2 == ClothingColor.Multicolor)
            return 0.5;

        var hueDiff = hsl1.HueDifference(hsl2);

        // Analogous colors (within 30 degrees)
        if (hueDiff <= 30)
            return 0.9;

        // Complementary colors (around 180 degrees)
        if (hueDiff >= 150 && hueDiff <= 180)
            return 0.85;

        // Triadic colors (around 120 degrees)
        if (hueDiff >= 100 && hueDiff <= 140)
            return 0.75;

        // Split-complementary (around 150 degrees)
        if (hueDiff >= 140 && hueDiff <= 160)
            return 0.7;

        // Clashing colors
        if (hueDiff >= 40 && hueDiff <= 80)
            return 0.3;

        return 0.5;
    }

    public static double GetOutfitColorScore(IEnumerable<ClothingColor> colors)
    {
        var colorList = colors.ToList();
        if (colorList.Count <= 1) return 1.0;

        var totalScore = 0.0;
        var pairCount = 0;

        for (var i = 0; i < colorList.Count; i++)
        {
            for (var j = i + 1; j < colorList.Count; j++)
            {
                totalScore += GetCompatibilityScore(colorList[i], colorList[j]);
                pairCount++;
            }
        }

        return pairCount > 0 ? totalScore / pairCount : 1.0;
    }

    private static HslColor GetHsl(ClothingColor color)
    {
        return ColorMap.GetValueOrDefault(color, new HslColor(0, 0, 0.5));
    }
}
