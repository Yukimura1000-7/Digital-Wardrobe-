using SmartWardrobe.Domain.Entities;
using SmartWardrobe.Domain.Enums;
using SmartWardrobe.Domain.Services;
using SmartWardrobe.Domain.ValueObjects;

namespace SmartWardrobe.Application.Features.Outfits.Services;

public class OutfitScoringService
{
    private const int MaxCombinations = 200;
    private const int RecentWornDays = 3;

    public List<ScoredOutfit> GenerateRecommendations(
        IReadOnlyList<ClothingItem> wardrobe,
        Mood? mood,
        WeatherSnapshot? weather,
        int count = 5)
    {
        var season = GetCurrentSeason(weather);
        var filtered = FilterItems(wardrobe, season, weather);
        var grouped = GroupByCategory(filtered);

        var hasSeparates = grouped.ContainsKey(ClothingCategory.Top) && grouped.ContainsKey(ClothingCategory.Bottom);
        var hasDresses = grouped.ContainsKey(ClothingCategory.Dress);
        if (!hasSeparates && !hasDresses)
            return new List<ScoredOutfit>();

        var combinations = GenerateCombinations(grouped);
        var scored = combinations
            .Select(items => new ScoredOutfit
            {
                Items = items,
                Score = CalculateScore(items, mood, weather)
            })
            .OrderByDescending(o => o.Score)
            .Take(count)
            .ToList();

        return scored;
    }

    private List<ClothingItem> FilterItems(
        IReadOnlyList<ClothingItem> wardrobe,
        Season season,
        WeatherSnapshot? weather)
    {
        var cutoff = DateTime.UtcNow.AddDays(-RecentWornDays);

        return wardrobe
            .Where(item => (item.Season & season) != Season.None)
            .Where(item => item.LastWornAt == null || item.LastWornAt < cutoff)
            .Where(item => IsWeatherAppropriate(item, weather))
            .ToList();
    }

    private Dictionary<ClothingCategory, List<ClothingItem>> GroupByCategory(List<ClothingItem> items)
    {
        return items
            .GroupBy(i => i.Category)
            .ToDictionary(g => g.Key, g => g.ToList());
    }

    private List<List<ClothingItem>> GenerateCombinations(
        Dictionary<ClothingCategory, List<ClothingItem>> grouped)
    {
        var tops = grouped.GetValueOrDefault(ClothingCategory.Top, new List<ClothingItem>());
        var bottoms = grouped.GetValueOrDefault(ClothingCategory.Bottom, new List<ClothingItem>());
        var dresses = grouped.GetValueOrDefault(ClothingCategory.Dress, new List<ClothingItem>());
        var shoes = grouped.GetValueOrDefault(ClothingCategory.Shoes, new List<ClothingItem>());
        var outerwear = grouped.GetValueOrDefault(ClothingCategory.Outerwear, new List<ClothingItem>());

        var combinations = new List<List<ClothingItem>>();

        foreach (var top in tops)
        {
            foreach (var bottom in bottoms)
            {
                AddShoesAndOuterwear(new List<ClothingItem> { top, bottom }, shoes, outerwear, combinations);
            }
        }

        // A dress is already a complete outfit; pair it with shoes/outerwear when available.
        foreach (var dress in dresses)
        {
            AddShoesAndOuterwear(new List<ClothingItem> { dress }, shoes, outerwear, combinations);
        }

        if (combinations.Count > MaxCombinations)
        {
            var rng = new Random(42);
            combinations = combinations.OrderBy(_ => rng.Next()).Take(MaxCombinations).ToList();
        }

        return combinations;
    }

    private static void AddShoesAndOuterwear(
        List<ClothingItem> baseCombo,
        List<ClothingItem> shoes,
        List<ClothingItem> outerwear,
        List<List<ClothingItem>> combinations)
    {
        if (shoes.Count > 0)
        {
            foreach (var shoe in shoes)
            {
                var combo = new List<ClothingItem>(baseCombo) { shoe };
                if (outerwear.Count > 0)
                {
                    foreach (var outer in outerwear)
                    {
                        combinations.Add(new List<ClothingItem>(combo) { outer });
                    }
                }
                else
                {
                    combinations.Add(combo);
                }
            }
        }
        else if (outerwear.Count > 0)
        {
            foreach (var outer in outerwear)
            {
                combinations.Add(new List<ClothingItem>(baseCombo) { outer });
            }
        }
        else
        {
            combinations.Add(baseCombo);
        }
    }

    private double CalculateScore(List<ClothingItem> items, Mood? mood, WeatherSnapshot? weather)
    {
        var colorScore = ColorCompatibilityService.GetOutfitColorScore(items.Select(i => i.Color));
        var styleScore = CalculateStyleConsistency(items);
        var moodScore = mood.HasValue ? CalculateMoodMatch(items, mood.Value) : 0.5;
        var weatherScore = weather != null ? CalculateWeatherMatch(items, weather) : 0.5;

        return colorScore * 0.3 + styleScore * 0.3 + moodScore * 0.2 + weatherScore * 0.2;
    }

    private double CalculateStyleConsistency(List<ClothingItem> items)
    {
        if (items.Count <= 1) return 1.0;

        var styles = items.Select(i => i.Style).ToList();
        var mostCommon = styles.GroupBy(s => s).OrderByDescending(g => g.Count()).First();

        return (double)mostCommon.Count() / styles.Count;
    }

    private double CalculateMoodMatch(List<ClothingItem> items, Mood mood)
    {
        var moodStyleMap = new Dictionary<Mood, ClothingStyle[]>
        {
            [Mood.Energetic] = [ClothingStyle.Sporty, ClothingStyle.Streetwear],
            [Mood.Relaxed] = [ClothingStyle.Casual, ClothingStyle.Bohemian],
            [Mood.Confident] = [ClothingStyle.Formal, ClothingStyle.Classic],
            [Mood.Creative] = [ClothingStyle.Bohemian, ClothingStyle.Streetwear],
            [Mood.Professional] = [ClothingStyle.Business, ClothingStyle.Formal, ClothingStyle.Classic],
            [Mood.Romantic] = [ClothingStyle.Romantic, ClothingStyle.Classic],
            [Mood.Adventurous] = [ClothingStyle.Sporty, ClothingStyle.Casual],
            [Mood.Cozy] = [ClothingStyle.Casual, ClothingStyle.Minimalist],
        };

        if (!moodStyleMap.TryGetValue(mood, out var matchingStyles))
            return 0.5;

        var matchCount = items.Count(i => matchingStyles.Contains(i.Style));
        return (double)matchCount / items.Count;
    }

    private double CalculateWeatherMatch(List<ClothingItem> items, WeatherSnapshot weather)
    {
        var score = 1.0;

        if (weather.Temperature < 5)
        {
            var hasOuterwear = items.Any(i => i.Category == ClothingCategory.Outerwear);
            if (!hasOuterwear) score -= 0.4;
            var hasWarmMaterials = items.Any(i =>
                i.Material is ClothingMaterial.Wool or ClothingMaterial.Fleece or ClothingMaterial.Cashmere);
            if (!hasWarmMaterials) score -= 0.2;
        }
        else if (weather.Temperature > 25)
        {
            var hasHeavyItems = items.Any(i =>
                i.Material is ClothingMaterial.Wool or ClothingMaterial.Fleece or ClothingMaterial.Leather);
            if (hasHeavyItems) score -= 0.3;
        }

        if (weather.Condition is WeatherCondition.Rain or WeatherCondition.Drizzle)
        {
            var hasWaterproof = items.Any(i =>
                i.Material is ClothingMaterial.Nylon or ClothingMaterial.Synthetic);
            if (!hasWaterproof) score -= 0.2;
        }

        return Math.Max(0, score);
    }

    private bool IsWeatherAppropriate(ClothingItem item, WeatherSnapshot? weather)
    {
        if (weather == null) return true;

        if (weather.Temperature > 25 && item.Category == ClothingCategory.Outerwear)
            return false;

        return true;
    }

    private Season GetCurrentSeason(WeatherSnapshot? weather)
    {
        if (weather != null)
        {
            return weather.Temperature switch
            {
                < 0 => Season.Winter,
                < 10 => Season.Autumn | Season.Winter,
                < 20 => Season.Spring | Season.Autumn,
                < 25 => Season.Spring | Season.Summer,
                _ => Season.Summer
            };
        }

        return DateTime.UtcNow.Month switch
        {
            12 or 1 or 2 => Season.Winter,
            3 or 4 or 5 => Season.Spring,
            6 or 7 or 8 => Season.Summer,
            _ => Season.Autumn
        };
    }
}

public class ScoredOutfit
{
    public List<ClothingItem> Items { get; set; } = new();
    public double Score { get; set; }
}
