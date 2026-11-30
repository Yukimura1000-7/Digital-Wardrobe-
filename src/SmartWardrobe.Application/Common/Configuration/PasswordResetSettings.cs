namespace SmartWardrobe.Application.Common.Configuration;

public class PasswordResetSettings
{
    public const string SectionName = "PasswordReset";

    /// <summary>
    /// Demo-only switch. When enabled, the reset code is returned in the API response
    /// instead of being delivered by email. Never enable this in production: anyone who
    /// can call the endpoint could take over any account.
    /// </summary>
    public bool ReturnCodeInResponse { get; set; }
}
