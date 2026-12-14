using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/accidents")]
public class AccidentsController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateAccidentRequest(
        DateTime? OccurredAt,
        string Location,
        string Severity,
        string Description,
        int Injuries,
        int VehiclesInvolved,
        double? Latitude,
        double? Longitude);

    public record UpdateAccidentStatusRequest(string Status);

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? severity, [FromQuery] string? status)
    {
        var query = db.Accidents.AsQueryable();
        if (!string.IsNullOrWhiteSpace(severity))
        {
            query = query.Where(a => a.Severity == severity.ToLower());
        }
        if (!string.IsNullOrWhiteSpace(status))
        {
            query = query.Where(a => a.Status == status.ToLower());
        }

        return Ok(await query.OrderByDescending(a => a.OccurredAt).ToListAsync());
    }

    [Authorize]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateAccidentRequest request)
    {
        var accident = new AccidentEntity
        {
            OccurredAt = request.OccurredAt ?? DateTime.UtcNow,
            Location = request.Location.Trim(),
            Severity = request.Severity.Trim().ToLowerInvariant(),
            Status = "reported",
            Description = request.Description.Trim(),
            ReporterId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty,
            ReporterName = User.FindFirstValue(ClaimTypes.Name) ?? "Driver",
            Injuries = Math.Max(0, request.Injuries),
            VehiclesInvolved = Math.Max(1, request.VehiclesInvolved),
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            CreatedAt = DateTime.UtcNow,
        };

        db.Accidents.Add(accident);
        await db.SaveChangesAsync();
        return Created($"/api/accidents/{accident.Id}", accident);
    }

    [Authorize(Roles = "admin")]
    [HttpPatch("{id}/status")]
    public async Task<IActionResult> UpdateStatus(string id, [FromBody] UpdateAccidentStatusRequest request)
    {
        var accident = await db.Accidents.FindAsync(id);
        if (accident is null)
        {
            return NotFound();
        }

        accident.Status = request.Status.Trim().ToLowerInvariant();
        await db.SaveChangesAsync();
        return Ok(accident);
    }
}
