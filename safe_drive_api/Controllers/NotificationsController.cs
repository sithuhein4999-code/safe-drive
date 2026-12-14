using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/notifications")]
public class NotificationsController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateNotificationRequest(
        string Title,
        string Message,
        string Type,
        string Audience);

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? type, [FromQuery] string? audience)
    {
        var query = db.Notifications.AsQueryable();
        if (!string.IsNullOrWhiteSpace(type))
        {
            query = query.Where(n => n.Type == type.ToLower());
        }
        if (!string.IsNullOrWhiteSpace(audience))
        {
            query = query.Where(n => n.Audience == audience.ToLower() || n.Audience == "all");
        }

        return Ok(await query.OrderByDescending(n => n.CreatedAt).ToListAsync());
    }

    [Authorize(Roles = "admin")]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateNotificationRequest request)
    {
        var notification = new NotificationEntity
        {
            Title = request.Title.Trim(),
            Message = request.Message.Trim(),
            Type = request.Type.Trim().ToLowerInvariant(),
            Audience = request.Audience.Trim().ToLowerInvariant(),
            CreatedAt = DateTime.UtcNow,
            IsRead = false,
        };

        db.Notifications.Add(notification);
        await db.SaveChangesAsync();
        return Created($"/api/notifications/{notification.Id}", notification);
    }

    [HttpPatch("{id}/read")]
    public async Task<IActionResult> MarkRead(string id)
    {
        var notification = await db.Notifications.FindAsync(id);
        if (notification is null)
        {
            return NotFound();
        }

        notification.IsRead = true;
        await db.SaveChangesAsync();
        return Ok(notification);
    }
}
