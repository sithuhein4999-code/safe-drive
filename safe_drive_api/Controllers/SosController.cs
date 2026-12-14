using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/sos")]
public class SosController(SafeDriveDbContext db) : ControllerBase
{
    public record TriggerSosRequest(
        string? LocationName,
        double? Latitude,
        double? Longitude,
        string? Note = null);

    [Authorize]
    [HttpPost]
    public async Task<IActionResult> Trigger([FromBody] TriggerSosRequest request)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        var user = await db.Users.FindAsync(userId);

        var locationName = string.IsNullOrWhiteSpace(request.LocationName)
            ? "Current device location (Taungoo)"
            : request.LocationName.Trim();

        var alert = new SosAlertEntity
        {
            UserId = user?.Id ?? userId,
            UserName = user?.FullName ?? (User.FindFirstValue(ClaimTypes.Name) ?? "Safe Drive User"),
            UserPhone = user?.Phone ?? string.Empty,
            UserRole = user?.Role ?? (User.FindFirstValue(ClaimTypes.Role) ?? "driver"),
            LocationName = locationName,
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            Status = "active",
            TriggeredAt = DateTime.UtcNow,
        };

        db.SosAlerts.Add(alert);

        // Also log an emergency notification for the admin notification centre
        db.Notifications.Add(new NotificationEntity
        {
            Title = $"SOS Emergency from {alert.UserName}",
            Message = $"Emergency SOS triggered at {locationName}. Contact: {alert.UserPhone}",
            Type = "emergency",
            Audience = "admins",
            CreatedAt = DateTime.UtcNow,
            IsRead = false,
        });

        await db.SaveChangesAsync();
        return Created($"/api/sos/{alert.Id}", alert);
    }

    [Authorize(Roles = "admin")]
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var all = await db.SosAlerts
            .OrderByDescending(s => s.TriggeredAt)
            .Take(50)
            .ToListAsync();
        return Ok(all);
    }

    [Authorize(Roles = "admin")]
    [HttpGet("active")]
    public async Task<IActionResult> GetActive()
    {
        var active = await db.SosAlerts
            .Where(s => s.Status == "active")
            .OrderByDescending(s => s.TriggeredAt)
            .ToListAsync();
        return Ok(active);
    }

    [Authorize(Roles = "admin")]
    [HttpPatch("{id}/acknowledge")]
    public async Task<IActionResult> Acknowledge(string id)
    {
        var alert = await db.SosAlerts.FindAsync(id);
        if (alert is null)
        {
            return NotFound(new { message = "SOS alert not found." });
        }

        alert.Status = "acknowledged";
        await db.SaveChangesAsync();
        return Ok(alert);
    }
}
