using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/users")]
[Authorize]
public class UsersController(SafeDriveDbContext db) : ControllerBase
{
    private readonly PasswordHasher<UserEntity> _hasher = new();

    public record CreateUserRequest(
        string FullName,
        string Email,
        string Phone,
        string Password,
        string Role,
        string? Address = null,
        string? LicenseNumber = null);

    public record UpdateStatusRequest(string Status);

    public record UpdateProfileRequest(
        string FullName,
        string Phone,
        string Address,
        string LicenseNumber);

    [HttpPut("me")]
    public async Task<IActionResult> UpdateMe([FromBody] UpdateProfileRequest request)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        var user = await db.Users.FindAsync(userId);
        if (user is null)
        {
            return NotFound(new { message = "User not found." });
        }

        if (!string.IsNullOrWhiteSpace(request.FullName))
        {
            user.FullName = request.FullName.Trim();
        }
        user.Phone = request.Phone.Trim();
        user.Address = request.Address.Trim();
        user.LicenseNumber = request.LicenseNumber.Trim();

        await db.SaveChangesAsync();
        return Ok(user);
    }

    [HttpGet]
    [Authorize(Roles = "admin")]
    public async Task<IActionResult> GetAll([FromQuery] string? role, [FromQuery] string? search)
    {
        var query = db.Users.AsQueryable();

        if (!string.IsNullOrWhiteSpace(role))
        {
            query = query.Where(u => u.Role == role.ToLower());
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLower();
            query = query.Where(u =>
                u.FullName.ToLower().Contains(term) ||
                u.Email.ToLower().Contains(term) ||
                u.Phone.ToLower().Contains(term));
        }

        var users = await query.OrderByDescending(u => u.CreatedAt).ToListAsync();
        return Ok(users);
    }

    [HttpPost]
    [Authorize(Roles = "admin")]
    public async Task<IActionResult> Create([FromBody] CreateUserRequest request)
    {
        var email = request.Email.Trim().ToLowerInvariant();
        if (string.IsNullOrWhiteSpace(request.FullName) ||
            string.IsNullOrWhiteSpace(email) ||
            string.IsNullOrWhiteSpace(request.Password) ||
            request.Password.Length < 8)
        {
            return BadRequest(new { message = "Full name, valid email, and password (8+ chars) are required." });
        }

        if (await db.Users.AnyAsync(u => u.Email.ToLower() == email))
        {
            return Conflict(new { message = "An account with this email already exists." });
        }

        var user = new UserEntity
        {
            FullName = request.FullName.Trim(),
            Email = email,
            Phone = request.Phone.Trim(),
            Role = string.IsNullOrWhiteSpace(request.Role) ? "driver" : request.Role.Trim().ToLowerInvariant(),
            Status = "active",
            Address = request.Address?.Trim() ?? string.Empty,
            LicenseNumber = request.LicenseNumber?.Trim() ?? string.Empty,
            IsVerified = true,
            CreatedAt = DateTime.UtcNow,
        };
        user.PasswordHash = _hasher.HashPassword(user, request.Password);

        db.Users.Add(user);
        await db.SaveChangesAsync();
        return Created($"/api/users/{user.Id}", user);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var user = await db.Users.FindAsync(id);
        return user is null ? NotFound(new { message = "User not found." }) : Ok(user);
    }

    [HttpPatch("{id}/status")]
    [Authorize(Roles = "admin")]
    public async Task<IActionResult> UpdateStatus(string id, [FromBody] UpdateStatusRequest request)
    {
        var user = await db.Users.FindAsync(id);
        if (user is null)
        {
            return NotFound(new { message = "User not found." });
        }

        var normalized = request.Status.Trim().ToLowerInvariant();
        user.Status = normalized;
        if (normalized == "active")
        {
            user.IsVerified = true;
            // Also approve any pending vehicles registered by this driver
            var pendingVehicles = await db.Vehicles
                .Where(v => v.UserId == user.Id && v.Status == "pending")
                .ToListAsync();
            foreach (var v in pendingVehicles)
            {
                v.Status = "active";
            }
        }
        else if (normalized == "rejected")
        {
            user.IsVerified = false;
        }

        await db.SaveChangesAsync();
        return Ok(user);
    }
}
