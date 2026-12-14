using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/reports")]
[Authorize(Roles = "admin")]
public class ReportsController(SafeDriveDbContext db) : ControllerBase
{
    [HttpGet("dashboard")]
    public async Task<IActionResult> Dashboard()
    {
        var totalUsers = await db.Users.CountAsync();
        var registeredDrivers = await db.Users.CountAsync(u => u.Role == "driver");
        var registeredVehicles = await db.Vehicles.CountAsync();
        var totalAccidents = await db.Accidents.CountAsync();
        var activeHazards = await db.RoadHazards.CountAsync(h => h.Status != "resolved");

        var hazardsByType = await db.RoadHazards
            .GroupBy(h => h.Type)
            .Select(g => new { type = g.Key, count = g.Count() })
            .ToListAsync();

        var accidentsBySeverity = await db.Accidents
            .GroupBy(a => a.Severity)
            .Select(g => new { severity = g.Key, count = g.Count() })
            .ToListAsync();

        return Ok(new
        {
            totalUsers,
            registeredDrivers,
            registeredVehicles,
            totalAccidents,
            activeHazards,
            hazardsByType,
            accidentsBySeverity,
            generatedAt = DateTime.UtcNow,
        });
    }
}
