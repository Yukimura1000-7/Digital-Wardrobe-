FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 5001

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ["src/SmartWardrobe.Domain/SmartWardrobe.Domain.csproj", "src/SmartWardrobe.Domain/"]
COPY ["src/SmartWardrobe.Application/SmartWardrobe.Application.csproj", "src/SmartWardrobe.Application/"]
COPY ["src/SmartWardrobe.Infrastructure/SmartWardrobe.Infrastructure.csproj", "src/SmartWardrobe.Infrastructure/"]
COPY ["src/SmartWardrobe.API/SmartWardrobe.API.csproj", "src/SmartWardrobe.API/"]
COPY ["src/SmartWardrobe.Marketplace/SmartWardrobe.Marketplace.csproj", "src/SmartWardrobe.Marketplace/"]
RUN dotnet restore "src/SmartWardrobe.API/SmartWardrobe.API.csproj"

COPY src/ src/
WORKDIR "/src/src/SmartWardrobe.API"
RUN dotnet build "SmartWardrobe.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "SmartWardrobe.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:5001
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "SmartWardrobe.API.dll"]
