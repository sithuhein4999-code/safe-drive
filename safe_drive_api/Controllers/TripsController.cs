using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/trips")]
[Authorize]
public class TripsController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateTripRequest(
        string RouteName,
        double DistanceKm,
        int DurationMinutes,
        int SafetyNotes = 0);

    [HttpGet]
    public async Task<IActionResult> GetMyTrips()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        var trips = await db.DrivingTrips
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.CompletedAt)
            .ToListAsync();
        return Ok(trips);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateTripRequest request)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        if (string.IsNullOrWhiteSpace(request.RouteName))
        {
            return BadRequest(new { message = "Route name is required." });
        }

        var trip = new DrivingTripEntity
        {
            UserId = userId,
            RouteName = request.RouteName.Trim(),
            DistanceKm = Math.Max(0.1, request.DistanceKm),
            DurationMinutes = Math.Max(1, request.DurationMinutes),
            SafetyNotes = Math.Max(0, request.SafetyNotes),
            CompletedAt = DateTime.UtcNow,
        };

        db.DrivingTrips.Add(trip);
        await db.SaveChangesAsync();
        return Created($"/api/trips/{trip.Id}", trip);
    }
}
