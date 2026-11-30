namespace SmartWardrobe.Application.Common.Exceptions;

/// <summary>
/// Thrown when the request is syntactically valid but cannot be processed
/// (for example an unsupported file type). Mapped to HTTP 400 by the API.
/// </summary>
public class BadRequestException : Exception
{
    public BadRequestException(string message) : base(message) { }
}
