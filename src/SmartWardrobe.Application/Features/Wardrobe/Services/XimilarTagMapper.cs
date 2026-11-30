using SmartWardrobe.Application.Features.Wardrobe.DTOs;
using SmartWardrobe.Domain.Enums;

namespace SmartWardrobe.Application.Features.Wardrobe.Services;

public record DetectedTag(string Name, double Probability);

/// <summary>
/// Maps the flat tags returned by Ximilar Photo Tagging and the dominant color
/// result to the app's clothing vocabulary. Kept pure so it can be unit tested.
/// </summary>
public static class XimilarTagMapper
{
    private static readonly HashSet<string> NoiseTags =
    [
        "design", "blank", "space", "studio", "background", "isolated", "template",
        "copy", "empty", "front", "back", "person", "model", "man", "woman", "young",
        "old", "adult", "fashion", "product", "photography", "indoor", "outdoor"
    ];

    private static readonly Dictionary<ClothingCategory, string[]> CategoryKeywords = new()
    {
        [ClothingCategory.Top] =
        [
            "t-shirt", "tshirt", "shirt", "blouse", "top", "sweater", "sweatshirt",
            "hoodie", "pullover", "tank", "polo", "cardigan", "jumper", "tunic", "bodysuit"
        ],
        [ClothingCategory.Bottom] =
        [
            "pants", "trousers", "jeans", "shorts", "skirt", "leggings", "sweatpants",
            "chinos", "culottes"
        ],
        [ClothingCategory.Dress] = ["dress", "gown", "jumpsuit", "overalls", "romper"],
        [ClothingCategory.Outerwear] =
        [
            "jacket", "coat", "blazer", "parka", "trench", "bomber", "windbreaker",
            "raincoat", "puffer", "vest", "cape"
        ],
        [ClothingCategory.Shoes] =
        [
            "shoe", "shoes", "sneaker", "sneakers", "boot", "boots", "sandal", "sandals",
            "heel", "heels", "loafer", "loafers", "trainers", "footwear", "slipper",
            "mule", "pump", "pumps"
        ],
        [ClothingCategory.Accessories] =
        [
            "bag", "handbag", "purse", "backpack", "tote", "clutch", "wallet", "belt",
            "hat", "cap", "beanie", "scarf", "sunglasses", "glasses", "watch",
            "necklace", "earring", "earrings", "bracelet", "ring", "glove", "gloves",
            "umbrella", "jewelry", "jewellery"
        ],
        [ClothingCategory.Underwear] =
        [
            "underwear", "bra", "panties", "briefs", "boxers", "socks", "tights",
            "lingerie"
        ],
        [ClothingCategory.Sportswear] =
        [
            "sportswear", "activewear", "gym", "tracksuit", "swimsuit", "bikini",
            "athletic", "jersey"
        ]
    };

    private static readonly Dictionary<ClothingStyle, string[]> StyleKeywords = new()
    {
        [ClothingStyle.Casual] = ["casual", "everyday", "relaxed"],
        [ClothingStyle.Formal] = ["formal", "evening", "gown"],
        [ClothingStyle.Business] = ["business", "office", "suit"],
        [ClothingStyle.Sporty] = ["sport", "sporty", "athletic", "gym", "running"],
        [ClothingStyle.Streetwear] = ["street", "urban", "skate"],
        [ClothingStyle.Bohemian] = ["boho", "bohemian", "hippie"],
        [ClothingStyle.Classic] = ["classic", "timeless", "elegant"],
        [ClothingStyle.Minimalist] = ["minimal", "minimalist", "simple"],
        [ClothingStyle.Romantic] = ["romantic", "feminine", "lace"],
        [ClothingStyle.Grunge] = ["grunge", "punk", "rock"]
    };

    private static readonly Dictionary<ClothingMaterial, string[]> MaterialKeywords = new()
    {
        [ClothingMaterial.Cotton] = ["cotton"],
        [ClothingMaterial.Polyester] = ["polyester"],
        [ClothingMaterial.Wool] = ["wool", "woolen"],
        [ClothingMaterial.Silk] = ["silk", "satin"],
        [ClothingMaterial.Linen] = ["linen"],
        [ClothingMaterial.Denim] = ["denim", "jean"],
        [ClothingMaterial.Leather] = ["leather"],
        [ClothingMaterial.Suede] = ["suede"],
        [ClothingMaterial.Nylon] = ["nylon"],
        [ClothingMaterial.Cashmere] = ["cashmere"],
        [ClothingMaterial.Fleece] = ["fleece"],
        [ClothingMaterial.Velvet] = ["velvet"],
        [ClothingMaterial.Synthetic] = ["synthetic", "acrylic", "spandex", "elastane"]
    };

    private static readonly Dictionary<ClothingPattern, string[]> PatternKeywords = new()
    {
        [ClothingPattern.Solid] = ["solid", "plain", "monochrome"],
        [ClothingPattern.Striped] = ["stripe", "striped", "stripes"],
        [ClothingPattern.Plaid] = ["plaid", "check", "checked", "tartan"],
        [ClothingPattern.Floral] = ["floral", "flower", "flowers"],
        [ClothingPattern.Polka] = ["polka", "dot", "dots"],
        [ClothingPattern.Geometric] = ["geometric", "geometry"],
        [ClothingPattern.Camo] = ["camo", "camouflage"],
        [ClothingPattern.Animal] = ["animal", "leopard", "zebra", "snake", "python"],
        [ClothingPattern.Abstract] = ["abstract"],
        [ClothingPattern.Graphic] = ["graphic", "print", "printed", "logo"]
    };

    private static readonly Dictionary<ClothingColor, string[]> ColorKeywords = new()
    {
        [ClothingColor.Black] = ["black"],
        [ClothingColor.White] = ["white", "offwhite"],
        [ClothingColor.Gray] = ["grey", "gray"],
        [ClothingColor.Navy] = ["navy", "darkblue"],
        [ClothingColor.Blue] = ["blue", "cobalt"],
        [ClothingColor.LightBlue] = ["lightblue", "skyblue", "babyblue"],
        [ClothingColor.Red] = ["red", "scarlet"],
        [ClothingColor.Burgundy] = ["burgundy", "maroon", "wine"],
        [ClothingColor.Pink] = ["pink", "rose"],
        [ClothingColor.Orange] = ["orange"],
        [ClothingColor.Yellow] = ["yellow", "mustard"],
        [ClothingColor.Green] = ["green", "emerald"],
        [ClothingColor.Olive] = ["olive", "khaki"],
        [ClothingColor.Brown] = ["brown", "chocolate", "camel"],
        [ClothingColor.Beige] = ["beige", "tan", "sand", "cream"],
        [ClothingColor.Purple] = ["purple", "violet", "lilac"],
        [ClothingColor.Teal] = ["teal", "turquoise", "cyan"],
        [ClothingColor.Coral] = ["coral", "salmon"],
        [ClothingColor.Gold] = ["gold", "golden"],
        [ClothingColor.Silver] = ["silver", "metallic"],
        [ClothingColor.Multicolor] = ["multicolor", "multicolour", "colorful", "colourful"]
    };

    private static readonly string[] ItemTypeKeywords =
    [
        "t-shirt", "shirt", "blouse", "sweater", "hoodie", "sweatshirt", "cardigan",
        "jacket", "coat", "blazer", "dress", "skirt", "pants", "jeans", "trousers",
        "shorts", "leggings", "sneakers", "boots", "sandals", "heels", "loafers",
        "bag", "handbag", "backpack", "hat", "cap", "scarf", "belt", "sunglasses",
        "watch", "necklace", "earrings", "gloves", "socks", "swimsuit", "top"
    ];

    public static ClothingPhotoAnalysisDto Map(IReadOnlyCollection<DetectedTag> tags, string? dominantColor)
    {
        var usefulTags = tags
            .Where(t => !string.IsNullOrWhiteSpace(t.Name))
            .Select(t => new DetectedTag(t.Name.Trim().ToLowerInvariant(), t.Probability))
            .OrderByDescending(t => t.Probability)
            .ToList();

        var category = MapCategory(usefulTags);
        var style = MapEnum(usefulTags, StyleKeywords);
        var material = MapEnum(usefulTags, MaterialKeywords);
        var pattern = MapEnum(usefulTags, PatternKeywords);
        var tagColor = MapTagColor(usefulTags);
        var color = tagColor ?? MapDominantColor(dominantColor);
        var itemType = FindBest(usefulTags, ItemTypeKeywords);
        var season = MapSeason(usefulTags);

        var confidence = new[]
            {
                ScoreFor(usefulTags, category is null ? null : CategoryKeywords[category.Value]),
                ScoreFor(usefulTags, style is null ? null : StyleKeywords[style.Value]),
                ScoreFor(usefulTags, material is null ? null : MaterialKeywords[material.Value]),
                ScoreFor(usefulTags, pattern is null ? null : PatternKeywords[pattern.Value]),
                tagColor is null ? 0 : ScoreFor(usefulTags, ColorKeywords[tagColor.Value]),
                itemType is null ? 0 : ScoreFor(usefulTags, [itemType])
            }
            .DefaultIfEmpty(0)
            .Max();

        var recognized = category is not null || color is not null || style is not null ||
                         material is not null || pattern is not null || itemType is not null;

        return new ClothingPhotoAnalysisDto
        {
            Category = category,
            Color = color,
            Style = style,
            Material = material,
            Pattern = pattern,
            Season = season,
            ItemType = itemType,
            Confidence = Math.Round(Math.Clamp(confidence, 0, 1), 2),
            Recognized = recognized,
            Tags = usefulTags
                .Where(t => t.Probability >= 0.2 && !NoiseTags.Contains(t.Name))
                .Select(t => t.Name)
                .Distinct()
                .Take(8)
                .ToList()
        };
    }

    private static ClothingCategory? MapCategory(IReadOnlyList<DetectedTag> tags)
    {
        ClothingCategory? bestCategory = null;
        var bestScore = 0.0;

        foreach (var (category, keywords) in CategoryKeywords)
        {
            var score = ScoreFor(tags, keywords);
            if (score > bestScore)
            {
                bestScore = score;
                bestCategory = category;
            }
        }

        return bestScore >= 0.2 ? bestCategory : null;
    }

    private static TEnum? MapEnum<TEnum>(IReadOnlyList<DetectedTag> tags, Dictionary<TEnum, string[]> map)
        where TEnum : struct, Enum
    {
        TEnum? best = null;
        var bestScore = 0.0;
        foreach (var (value, keywords) in map)
        {
            var score = ScoreFor(tags, keywords);
            if (score > bestScore)
            {
                bestScore = score;
                best = value;
            }
        }

        return bestScore >= 0.35 ? best : null;
    }

    private static ClothingColor? MapTagColor(IReadOnlyList<DetectedTag> tags)
    {
        return MapEnum(tags, ColorKeywords);
    }

    private static ClothingColor? MapDominantColor(string? name)
    {
        if (string.IsNullOrWhiteSpace(name)) return null;
        var normalized = name.Trim().ToLowerInvariant();

        foreach (var (color, keywords) in ColorKeywords)
        {
            if (keywords.Any(k => normalized.Contains(k))) return color;
        }

        return null;
    }

    private static Season MapSeason(IReadOnlyList<DetectedTag> tags)
    {
        var names = tags.Select(t => t.Name).ToList();
        var has = (string keyword) => names.Any(n => n.Contains(keyword, StringComparison.OrdinalIgnoreCase));

        if (has("winter")) return Season.Winter;
        if (has("summer")) return Season.Summer;
        if (has("autumn") || has("fall")) return Season.Autumn;
        if (has("spring")) return Season.Spring;
        return Season.AllYear;
    }

    private static string? FindBest(IReadOnlyList<DetectedTag> tags, IEnumerable<string> keywords)
    {
        DetectedTag? best = null;
        foreach (var keyword in keywords)
        {
            var match = tags
                .Where(t => t.Name.Contains(keyword, StringComparison.OrdinalIgnoreCase))
                .OrderByDescending(t => t.Probability)
                .FirstOrDefault();
            if (match is null) continue;
            if (best is null || match.Probability > best.Probability) best = match;
        }

        return best?.Name;
    }

    private static double ScoreFor(IReadOnlyList<DetectedTag> tags, IEnumerable<string>? keywords)
    {
        if (keywords is null) return 0;
        var score = 0.0;
        foreach (var tag in tags)
        {
            foreach (var keyword in keywords)
            {
                if (tag.Name.Contains(keyword, StringComparison.OrdinalIgnoreCase))
                {
                    score = Math.Max(score, tag.Probability);
                }
            }
        }
        return score;
    }
}
