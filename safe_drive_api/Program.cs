using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Npgsql;
using SafeDrive.Api.Data;
using SafeDrive.Api.Services;

AppContext.SetSwitch("Npgsql.EnableLegacyTimestampBehavior", true);

var builder = WebApplication.CreateBuilder(args);

// Bind to Render's PORT environment variable when deployed
var renderPort = Environment.GetEnvironmentVariable("PORT");
if (!string.IsNullOrWhiteSpace(renderPort))
{
    builder.WebHost.UseUrls($"http://0.0.0.0:{renderPort}");
}

builder.Services.AddControllers();
builder.Services.AddOpenApi();

// Database: use Neon PostgreSQL when DATABASE_URL or ConnectionStrings:Postgres is set,
// otherwise fall back to local SQLite for zero-setup development.
var rawPostgres = Environment.GetEnvironmentVariable("DATABASE_URL")
    ?? builder.Configuration.GetConnectionString("Postgres");

if (!string.IsNullOrWhiteSpace(rawPostgres))
{
    var npgsqlConn = NormalizePostgresConnectionString(rawPostgres);
    builder.Services.AddDbContext<SafeDriveDbContext>(options =>
        options.UseNpgsql(npgsqlConn));
}
else
{
    var sqliteConn = builder.Configuration.GetConnectionString("Sqlite")
        ?? "Data Source=safe_drive_dev.db";
    builder.Services.AddDbContext<SafeDriveDbContext>(options =>
        options.UseSqlite(sqliteConn));
}

// JWT Authentication
builder.Services.AddSingleton<JwtTokenService>();
var jwtKey = builder.Configuration["Jwt:Key"]
    ?? throw new InvalidOperationException("Jwt:Key is not configured.");

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
        };
    });

builder.Services.AddAuthorization();

// CORS for Flutter Web & local clients
builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterDev", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyHeader()
              .AllowAnyMethod();
    });
});

var app = builder.Build();

// Ensure DB exists and seed Taungoo demo accounts & records
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<SafeDriveDbContext>();
    DbSeeder.Seed(db);
}

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

var uploadsDir = Path.Combine(app.Environment.ContentRootPath, "wwwroot", "uploads");
Directory.CreateDirectory(uploadsDir);
app.UseStaticFiles();
app.UseCors("FlutterDev");
app.UseAuthentication();
app.UseAuthorization();

var activeDb = !string.IsNullOrWhiteSpace(rawPostgres) ? "PostgreSQL" : "SQLite";
app.MapGet("/api/health", () => Results.Ok(new
{
    status = "ok",
    service = "SafeDrive.Api",
    database = activeDb,
    region = "Taungoo",
    utc = DateTime.UtcNow,
}));

app.MapControllers();

app.Run();

static string NormalizePostgresConnectionString(string raw)
{
    var trimmed = raw.Trim();
    if (!trimmed.StartsWith("postgres://", StringComparison.OrdinalIgnoreCase) &&
        !trimmed.StartsWith("postgresql://", StringComparison.OrdinalIgnoreCase))
    {
        return trimmed;
    }

    var uri = new Uri(trimmed);
    var userInfo = uri.UserInfo.Split(':', 2);
    var csb = new NpgsqlConnectionStringBuilder
    {
        Host = uri.Host,
        Port = uri.Port > 0 ? uri.Port : 5432,
        Database = uri.AbsolutePath.TrimStart('/'),
        Username = Uri.UnescapeDataString(userInfo[0]),
        Password = userInfo.Length > 1 ? Uri.UnescapeDataString(userInfo[1]) : string.Empty,
        SslMode = SslMode.Prefer,
    };

    return csb.ConnectionString;
}
