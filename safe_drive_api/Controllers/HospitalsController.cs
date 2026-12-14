using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/hospitals")]
public class HospitalsController(SafeDriveDbContext db) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? category, [FromQuery] string? search)
    {
        var query = db.Hospitals.AsQueryable();

        if (!string.IsNullOrWhiteSpace(category))
        {
            query = query.Where(h => h.Category.ToLower() == category.Trim().ToLower());
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLower();
            query = query.Where(h =>
                h.Name.ToLower().Contains(term) ||
                h.Address.ToLower().Contains(term) ||
                h.ServicesCsv.ToLower().Contains(term));
        }

        var rows = await query.OrderByDescending(h => h.IsEmergencyReady).ToListAsync();
        var result = rows.Select(h => new
        {
            h.Id,
            h.Name,
            h.Category,
            h.Address,
            h.Hours,
            services = h.ServicesCsv.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries),
            h.IsEmergencyReady,
            h.Note,
        });

        return Ok(result);
    }
}
