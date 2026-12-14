using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Data;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/emergency-contacts")]
public class EmergencyContactsController(SafeDriveDbContext db) : ControllerBase
{
    public record CreateEmergencyContactRequest(
        string Name,
        string Category,
        string Phone,
        string Description);

    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var contacts = await db.EmergencyContacts
            .Where(c => c.IsActive)
            .OrderBy(c => c.Id)
            .ToListAsync();
        return Ok(contacts);
    }

    [Authorize(Roles = "admin")]
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateEmergencyContactRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest(new { message = "Contact name is required." });
        }

        var contact = new EmergencyContactEntity
        {
            Name = request.Name.Trim(),
            Category = string.IsNullOrWhiteSpace(request.Category) ? "Emergency" : request.Category.Trim(),
            Phone = request.Phone.Trim(),
            Description = request.Description.Trim(),
            IsActive = true,
        };

        db.EmergencyContacts.Add(contact);
        await db.SaveChangesAsync();
        return Created($"/api/emergency-contacts/{contact.Id}", contact);
    }
}
