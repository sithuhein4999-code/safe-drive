using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace SafeDrive.Api.Controllers;

[ApiController]
[Route("api/uploads")]
[Authorize]
public class UploadsController(IWebHostEnvironment env) : ControllerBase
{
    private static readonly HashSet<string> AllowedExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".jpg", ".jpeg", ".png", ".webp",
    };

    private const long MaxFileSizeBytes = 5 * 1024 * 1024; // 5 MB

    [HttpPost]
    [RequestSizeLimit(MaxFileSizeBytes)]
    public Task<IActionResult> UploadImage(IFormFile? file) => SaveImageAsync(file);

    [AllowAnonymous]
    [HttpPost("registration")]
    [RequestSizeLimit(MaxFileSizeBytes)]
    public Task<IActionResult> UploadRegistrationImage(IFormFile? file) => SaveImageAsync(file);

    private async Task<IActionResult> SaveImageAsync(IFormFile? file)
    {
        if (file is null || file.Length == 0)
        {
            return BadRequest(new { message = "Please attach an image file." });
        }

        if (file.Length > MaxFileSizeBytes)
        {
            return BadRequest(new { message = "Image must be 5 MB or smaller." });
        }

        var ext = Path.GetExtension(file.FileName);
        if (string.IsNullOrWhiteSpace(ext) || !AllowedExtensions.Contains(ext))
        {
            return BadRequest(new { message = "Only .jpg, .jpeg, .png and .webp images are allowed." });
        }

        var webRoot = env.WebRootPath ?? Path.Combine(env.ContentRootPath, "wwwroot");
        var uploadDir = Path.Combine(webRoot, "uploads");
        Directory.CreateDirectory(uploadDir);

        var fileName = $"{DateTime.UtcNow:yyyyMMddHHmmss}_{Guid.NewGuid():N}{ext.ToLowerInvariant()}";
        var fullPath = Path.Combine(uploadDir, fileName);

        await using var stream = new FileStream(fullPath, FileMode.Create);
        await file.CopyToAsync(stream);

        return Created($"/uploads/{fileName}", new
        {
            fileName,
            url = $"/uploads/{fileName}",
            sizeBytes = file.Length,
            uploadedAt = DateTime.UtcNow,
        });
    }
}
