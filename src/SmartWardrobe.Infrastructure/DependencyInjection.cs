using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using Npgsql;
using SmartWardrobe.Application.Common.Configuration;
using SmartWardrobe.Application.Common.Interfaces;
using SmartWardrobe.Infrastructure.Configuration;
using SmartWardrobe.Infrastructure.Persistence;
using SmartWardrobe.Infrastructure.Services;

namespace SmartWardrobe.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructureServices(
        this IServiceCollection services,
        IConfiguration configuration,
        string contentRootPath)
    {
        // EF Core + PostgreSQL
        var connectionString = configuration.GetConnectionString("DefaultConnection");
        var dataSourceBuilder = new NpgsqlDataSourceBuilder(connectionString);
        dataSourceBuilder.EnableDynamicJson();
        var dataSource = dataSourceBuilder.Build();

        services.AddDbContext<ApplicationDbContext>(options =>
            options.UseNpgsql(dataSource));

        services.AddScoped<IApplicationDbContext>(provider =>
            provider.GetRequiredService<ApplicationDbContext>());

        // Redis (optional in local development — fall back to an in-memory cache
        // when no connection string is configured, so weather and password reset
        // do not hang on an unreachable Redis instance).
        var redisConnection = configuration.GetConnectionString("Redis");
        if (string.IsNullOrWhiteSpace(redisConnection))
        {
            services.AddDistributedMemoryCache();
        }
        else
        {
            services.AddStackExchangeRedisCache(options =>
            {
                options.Configuration = redisConnection;
                options.InstanceName = "SmartWardrobe:";
            });
        }

        // Configuration
        services.Configure<JwtSettings>(configuration.GetSection(JwtSettings.SectionName));
        services.Configure<WeatherApiSettings>(configuration.GetSection(WeatherApiSettings.SectionName));
        services.Configure<XimilarSettings>(configuration.GetSection(XimilarSettings.SectionName));
        services.Configure<FileStorageSettings>(configuration.GetSection(FileStorageSettings.SectionName));
        services.Configure<PasswordResetSettings>(configuration.GetSection(PasswordResetSettings.SectionName));

        // Resolve the upload directory once, against the content root, so that the
        // storage service and the static-file middleware always point to the same place.
        services.PostConfigure<FileStorageSettings>(settings =>
        {
            var basePath = string.IsNullOrWhiteSpace(settings.BasePath) ? "uploads" : settings.BasePath;
            settings.BasePath = Path.GetFullPath(basePath, contentRootPath);
        });

        // JWT Authentication
        var jwtSettings = configuration.GetSection(JwtSettings.SectionName).Get<JwtSettings>();
        if (jwtSettings is null || string.IsNullOrWhiteSpace(jwtSettings.Secret))
            throw new InvalidOperationException(
                "JwtSettings:Secret is not configured. Set it via configuration or the JwtSettings__Secret environment variable.");
        services.AddAuthentication(options =>
        {
            options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
            options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
        })
        .AddJwtBearer(options =>
        {
            options.TokenValidationParameters = new TokenValidationParameters
            {
                ValidateIssuer = true,
                ValidateAudience = true,
                ValidateLifetime = true,
                ValidateIssuerSigningKey = true,
                ValidIssuer = jwtSettings.Issuer,
                ValidAudience = jwtSettings.Audience,
                IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Secret)),
                ClockSkew = TimeSpan.Zero
            };
        });

        // Services
        services.AddScoped<ITokenService, TokenService>();
        services.AddScoped<ICurrentUserService, CurrentUserService>();
        services.AddScoped<IFileStorageService, FileStorageService>();
        services.AddScoped<ICacheService, RedisCacheService>();

        // Weather HttpClient
        services.AddHttpClient<IWeatherService, WeatherService>();

        // Ximilar runs server-side so the API token is never shipped to the client.
        services.AddHttpClient<IClothingPhotoAnalyzer, XimilarClothingPhotoAnalyzer>(client =>
        {
            client.Timeout = TimeSpan.FromSeconds(30);
        });

        services.AddHttpContextAccessor();

        return services;
    }
}
