using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/road-hazards")]
public class RoadHazardsController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateHazardRequest(
        string Type,
        string Location,
        string Severity,
        string Description,
        double? Latitude,
        double? Longitude);

    public record UpdateHazardStatusRequest(string Status);

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? type, [FromQuery] string? status)
    {
        var query = db.RoadHazards.AsQueryable();
        if (!string.IsNullOrWhiteSpace(type))
        {
            query = query.Where(h => h.Type == type.ToLower());
        }
        if (!string.IsNullOrWhiteSpace(status))
        {
            query = query.Where(h => h.Status == status.ToLower());
        }

        return Ok(await query.OrderByDescending(h => h.ReportedAt).ToListAsync());
    }

    [Authorize]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateHazardRequest request)
    {
        var hazard = new RoadHazardEntity
        {
            Type = request.Type.Trim().ToLowerInvariant(),
            Location = request.Location.Trim(),
            Severity = request.Severity.Trim().ToLowerInvariant(),
            Status = "pending",
            Description = request.Description.Trim(),
            ReportedBy = User.FindFirstValue(ClaimTypes.Name) ?? "Community user",
            Latitude = request.Latitude,
            Longitude = request.Longitude,
            ReportedAt = DateTime.UtcNow,
        };

        db.RoadHazards.Add(hazard);
        await db.SaveChangesAsync();
        return Created($"/api/road-hazards/{hazard.Id}", hazard);
    }

    [Authorize(Roles = "admin")]
    [HttpPatch("{id}/status")]
    public async Task<IActionResult> UpdateStatus(string id, [FromBody] UpdateHazardStatusRequest request)
    {
        var hazard = await db.RoadHazards.FindAsync(id);
        if (hazard is null)
        {
            return NotFound();
        }

        hazard.Status = request.Status.Trim().ToLowerInvariant();
        await db.SaveChangesAsync();
        return Ok(hazard);
    }
}
