using System.Net;
using System.Text.Json;
using FluentValidation;
using Microsoft.EntityFrameworkCore;
using SmartWardrobe.Application.Common.Exceptions;

namespace SmartWardrobe.API.Middleware;

public class ExceptionHandlingMiddleware
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private readonly RequestDelegate _next;
    private readonly ILogger<ExceptionHandlingMiddleware> _logger;

    public ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (OperationCanceledException) when (context.RequestAborted.IsCancellationRequested)
        {
            // The client disconnected; there is no response to write.
        }
        catch (Exception ex)
        {
            await HandleExceptionAsync(context, ex);
        }
    }

    private async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        var (statusCode, response) = exception switch
        {
            ValidationException validationEx => (
                HttpStatusCode.BadRequest,
                new ErrorResponse
                {
                    Message = "Validation failed.",
                    Errors = validationEx.Errors.Select(e => e.ErrorMessage).Distinct().ToList()
                }),
            BadRequestException badRequestEx => (
                HttpStatusCode.BadRequest,
                new ErrorResponse { Message = badRequestEx.Message }),
            NotFoundException notFoundEx => (
                HttpStatusCode.NotFound,
                new ErrorResponse { Message = notFoundEx.Message }),
            ForbiddenAccessException forbiddenEx => (
                HttpStatusCode.Forbidden,
                new ErrorResponse { Message = forbiddenEx.Message }),
            UnauthorizedAccessException => (
                HttpStatusCode.Unauthorized,
                new ErrorResponse { Message = "Unauthorized." }),
            DbUpdateException => (
                HttpStatusCode.Conflict,
                new ErrorResponse { Message = "The data could not be saved because of a conflict." }),
            _ => (
                HttpStatusCode.InternalServerError,
                new ErrorResponse { Message = "An unexpected error occurred." })
        };

        if (statusCode == HttpStatusCode.InternalServerError)
            _logger.LogError(exception, "Unhandled exception");

        if (context.Response.HasStarted)
        {
            _logger.LogWarning("Cannot write an error response because the response has already started.");
            return;
        }

        context.Response.Clear();
        context.Response.ContentType = "application/json";
        context.Response.StatusCode = (int)statusCode;

        var json = JsonSerializer.Serialize(response, JsonOptions);
        await context.Response.WriteAsync(json);
    }
}

public class ErrorResponse
{
    public string Message { get; set; } = string.Empty;
    public List<string>? Errors { get; set; }
}
