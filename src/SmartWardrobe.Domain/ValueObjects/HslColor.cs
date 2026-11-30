namespace SmartWardrobe.Domain.ValueObjects;

public record HslColor(double Hue, double Saturation, double Lightness)
{
    public double HueDifference(HslColor other)
    {
        var diff = Math.Abs(Hue - other.Hue);
        return diff > 180 ? 360 - diff : diff;
    }

    public bool IsNeutral => Saturation < 0.15 || Lightness < 0.1 || Lightness > 0.9;
}
