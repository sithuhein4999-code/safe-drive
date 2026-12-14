using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;
using SafeDrive.Api.Services;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController(SafeDriveDbContext db, JwtTokenService jwt) : ControllerBase
{
    private readonly PasswordHasher<UserEntity> _hasher = new();

    public record LoginRequest(string Email, string Password);

    public record RegisterRequest(
        string FullName,
        string Email,
        string Phone,
        string Password,
        string? Role = null,
        string? Address = null,
        string? LicenseNumber = null,
        string? EmergencyContact = null,
        string? DriverLicenseImageUrl = null,
        string? DriverLicenseBackImageUrl = null,
        string? VehicleNumber = null,
        string? VehicleLicenseNumber = null,
        string? VehicleLicenseImageUrl = null,
        string? VehicleLicenseBackImageUrl = null,
        string? VehicleType = null,
        string? VehicleMake = null,
        string? VehicleModel = null,
        string? VehicleColor = null);

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest request)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email.ToLower() == email);
        if (user is null)
        {
            return Unauthorized(new { message = "Invalid email or password." });
        }

        var result = _hasher.VerifyHashedPassword(user, user.PasswordHash, request.Password);
        if (result == PasswordVerificationResult.Failed)
        {
            return Unauthorized(new { message = "Invalid email or password." });
        }

        if (user.Status == "pending")
        {
            return StatusCode(403, new { message = "Your driver registration is pending administrator approval." });
        }

        if (user.Status == "rejected")
        {
            return StatusCode(403, new { message = "Your driver registration was rejected by an administrator." });
        }

        if (user.Status == "suspended")
        {
            return StatusCode(403, new { message = "This account has been suspended." });
        }

        var accessToken = jwt.GenerateAccessToken(user);
        return Ok(new
        {
            accessToken,
            refreshToken = Convert.ToBase64String(Guid.NewGuid().ToByteArray()),
            user,
        });
    }

    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterRequest request)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        if (string.IsNullOrWhiteSpace(request.FullName) ||
            string.IsNullOrWhiteSpace(email) ||
            string.IsNullOrWhiteSpace(request.Password) ||
            request.Password.Length < 8)
        {
            return BadRequest(new { message = "Full name, valid email, and a password of at least 8 characters are required." });
        }

        if (await db.Users.AnyAsync(u => u.Email.ToLower() == email))
        {
            return Conflict(new { message = "An account with this email already exists." });
        }

        var allowedPublicRoles = new[] { "driver", "public_user" };
        var requestedRole = request.Role?.Trim().ToLowerInvariant();
        var role = requestedRole is not null && allowedPublicRoles.Contains(requestedRole)
            ? requestedRole
            : "driver";

        var isDriver = role == "driver";
        var user = new UserEntity
        {
            FullName = request.FullName.Trim(),
            Email = email,
            Phone = request.Phone.Trim(),
            Role = role,
            Status = isDriver ? "pending" : "active",
            Address = request.Address?.Trim() ?? string.Empty,
            LicenseNumber = request.LicenseNumber?.Trim() ?? string.Empty,
            EmergencyContact = request.EmergencyContact?.Trim() ?? string.Empty,
            DriverLicenseImageUrl = request.DriverLicenseImageUrl?.Trim() ?? string.Empty,
            DriverLicenseBackImageUrl = request.DriverLicenseBackImageUrl?.Trim() ?? string.Empty,
            IsVerified = !isDriver,
            CreatedAt = DateTime.UtcNow,
        };
        user.PasswordHash = _hasher.HashPassword(user, request.Password);

        db.Users.Add(user);

        if (isDriver && !string.IsNullOrWhiteSpace(request.VehicleNumber))
        {
            var plate = request.VehicleNumber.Trim().ToUpperInvariant();
            if (await db.Vehicles.AnyAsync(v => v.RegistrationNumber == plate))
            {
                return Conflict(new { message = "A vehicle with this plate number is already registered." });
            }

            db.Vehicles.Add(new VehicleEntity
            {
                UserId = user.Id,
                RegistrationNumber = plate,
                VehicleLicenseNumber = request.VehicleLicenseNumber?.Trim() ?? string.Empty,
                VehicleLicenseImageUrl = request.VehicleLicenseImageUrl?.Trim() ?? string.Empty,
                VehicleLicenseBackImageUrl = request.VehicleLicenseBackImageUrl?.Trim() ?? string.Empty,
                Type = string.IsNullOrWhiteSpace(request.VehicleType)
                    ? "car"
                    : request.VehicleType.Trim().ToLowerInvariant(),
                Make = request.VehicleMake?.Trim() ?? string.Empty,
                Model = request.VehicleModel?.Trim() ?? string.Empty,
                Color = request.VehicleColor?.Trim() ?? string.Empty,
                Year = DateTime.UtcNow.Year,
                Status = "pending",
                CreatedAt = DateTime.UtcNow,
            });
        }

        await db.SaveChangesAsync();

        if (isDriver)
        {
            return Created($"/api/users/{user.Id}", new
            {
                pendingApproval = true,
                message = "Driver registration submitted. Please wait for administrator approval before signing in.",
                user,
            });
        }

        var accessToken = jwt.GenerateAccessToken(user);
        return Created($"/api/users/{user.Id}", new
        {
            pendingApproval = false,
            accessToken,
            refreshToken = Convert.ToBase64String(Guid.NewGuid().ToByteArray()),
            user,
        });
    }

    [Authorize]
    [HttpGet("me")]
    public async Task<IActionResult> Me()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var user = await db.Users.FindAsync(userId);
        return user is null ? NotFound() : Ok(user);
    }
}
