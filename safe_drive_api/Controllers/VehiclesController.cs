using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/vehicles")]
[Authorize]
public class VehiclesController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateVehicleRequest(
        string RegistrationNumber,
        string Make,
        string Model,
        int Year,
        string Type,
        string Color,
        string? UserId = null);

    public record UpdateVehicleStatusRequest(string Status);

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? status)
    {
        var isAdmin = User.IsInRole("admin");
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

        var query = db.Vehicles.AsQueryable();
        if (!isAdmin && !string.IsNullOrEmpty(userId))
        {
            query = query.Where(v => v.UserId == userId);
        }

        if (!string.IsNullOrWhiteSpace(status))
        {
            query = query.Where(v => v.Status == status.ToLower());
        }

        var vehicles = await query.OrderByDescending(v => v.CreatedAt).ToListAsync();
        var userNames = await db.Users
            .ToDictionaryAsync(u => u.Id, u => u.FullName);

        var result = vehicles.Select(v => new
        {
            v.Id,
            ownerId = v.UserId,
            ownerName = userNames.TryGetValue(v.UserId, out var name) ? name : string.Empty,
            v.RegistrationNumber,
            v.Make,
            v.Model,
            v.Year,
            v.Type,
            v.Color,
            v.Status,
            v.CreatedAt,
        });

        return Ok(result);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateVehicleRequest request)
    {
        var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty;
        var ownerId = User.IsInRole("admin") && !string.IsNullOrWhiteSpace(request.UserId)
            ? request.UserId.Trim()
            : currentUserId;

        var plate = request.RegistrationNumber.Trim().ToUpperInvariant();
        if (string.IsNullOrWhiteSpace(plate))
        {
            return BadRequest(new { message = "Registration number is required." });
        }

        if (await db.Vehicles.AnyAsync(v => v.RegistrationNumber == plate))
        {
            return Conflict(new { message = "A vehicle with this registration number already exists." });
        }

        var vehicle = new VehicleEntity
        {
            UserId = ownerId,
            RegistrationNumber = plate,
            Make = request.Make.Trim(),
            Model = request.Model.Trim(),
            Year = request.Year > 1950 ? request.Year : DateTime.UtcNow.Year,
            Type = string.IsNullOrWhiteSpace(request.Type) ? "car" : request.Type.Trim().ToLowerInvariant(),
            Color = request.Color.Trim(),
            Status = User.IsInRole("admin") ? "active" : "pending",
            CreatedAt = DateTime.UtcNow,
        };

        db.Vehicles.Add(vehicle);
        await db.SaveChangesAsync();

        var owner = await db.Users.FindAsync(ownerId);
        return Created($"/api/vehicles/{vehicle.Id}", new
        {
            vehicle.Id,
            ownerId = vehicle.UserId,
            ownerName = owner?.FullName ?? string.Empty,
            vehicle.RegistrationNumber,
            vehicle.Make,
            vehicle.Model,
            vehicle.Year,
            vehicle.Type,
            vehicle.Color,
            vehicle.Status,
            vehicle.CreatedAt,
        });
    }

    [HttpPatch("{id}/status")]
    [Authorize(Roles = "admin")]
    public async Task<IActionResult> UpdateStatus(string id, [FromBody] UpdateVehicleStatusRequest request)
    {
        var vehicle = await db.Vehicles.FindAsync(id);
        if (vehicle is null)
        {
            return NotFound(new { message = "Vehicle not found." });
        }

        vehicle.Status = request.Status.Trim().ToLowerInvariant();
        await db.SaveChangesAsync();

        var owner = await db.Users.FindAsync(vehicle.UserId);
        return Ok(new
        {
            vehicle.Id,
            ownerId = vehicle.UserId,
            ownerName = owner?.FullName ?? string.Empty,
            vehicle.RegistrationNumber,
            vehicle.Make,
            vehicle.Model,
            vehicle.Year,
            vehicle.Type,
            vehicle.Color,
            vehicle.Status,
            vehicle.CreatedAt,
        });
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(string id)
    {
        var vehicle = await db.Vehicles.FindAsync(id);
        if (vehicle is null)
        {
            return NotFound();
        }

        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!User.IsInRole("admin") && vehicle.UserId != userId)
        {
            return Forbid();
        }

        db.Vehicles.Remove(vehicle);
        await db.SaveChangesAsync();
        return NoContent();
    }
}
