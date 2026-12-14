using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/safety-tips")]
public class SafetyTipsController(SafeDriveDbContext db) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] string? category)
    {
        var query = db.SafetyTips.AsQueryable();

        if (!string.IsNullOrWhiteSpace(category))
        {
            query = query.Where(t => t.Category.ToLower() == category.Trim().ToLower());
        }

        var rows = await query.ToListAsync();
        var result = rows.Select(t => new
        {
            t.Id,
            t.Title,
            t.Category,
            t.Summary,
            checklist = t.ChecklistPipe.Split('|', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries),
        });

        return Ok(result);
    }
}
