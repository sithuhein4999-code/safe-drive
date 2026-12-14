using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace SafeDrive.Api.Models;

public class UserEntity
{
    [Key]
    public string Id { get; set; } = $"USR-{Guid.NewGuid().ToString("N")[..8].ToUpperInvariant()}";

    [Required, MaxLength(120)]
    public string FullName { get; set; } = string.Empty;

    [Required, MaxLength(160)]
    public string Email { get; set; } = string.Empty;

    [JsonIgnore]
    public string PasswordHash { get; set; } = string.Empty;

    [MaxLength(40)]
    public string Phone { get; set; } = string.Empty;

    /// <summary>driver | public_user | admin | emergency_responder</summary>
    [MaxLength(32)]
    public string Role { get; set; } = "driver";

    /// <summary>active | pending | inactive | suspended</summary>
    [MaxLength(24)]
    public string Status { get; set; } = "active";

    [MaxLength(250)]
    public string Address { get; set; } = string.Empty;

    [MaxLength(64)]
    public string LicenseNumber { get; set; } = string.Empty;

    [MaxLength(64)]
    public string EmergencyContact { get; set; } = string.Empty;

    [MaxLength(300)]
    public string DriverLicenseImageUrl { get; set; } = string.Empty;

    [MaxLength(300)]
    public string DriverLicenseBackImageUrl { get; set; } = string.Empty;

    public bool IsVerified { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class VehicleEntity
{
    [Key]
    public string Id { get; set; } = $"VEH-{Guid.NewGuid().ToString("N")[..8].ToUpperInvariant()}";

    [Required, MaxLength(64)]
    public string UserId { get; set; } = string.Empty;

    [Required, MaxLength(40)]
    public string RegistrationNumber { get; set; } = string.Empty;

    [MaxLength(64)]
    public string VehicleLicenseNumber { get; set; } = string.Empty;

    [MaxLength(300)]
    public string VehicleLicenseImageUrl { get; set; } = string.Empty;

    [MaxLength(300)]
    public string VehicleLicenseBackImageUrl { get; set; } = string.Empty;

    [MaxLength(60)]
    public string Make { get; set; } = string.Empty;

    [MaxLength(60)]
    public string Model { get; set; } = string.Empty;

    public int Year { get; set; } = DateTime.UtcNow.Year;

    /// <summary>car | motorcycle | truck | bus | van | three_wheeler</summary>
    [MaxLength(32)]
    public string Type { get; set; } = "car";

    [MaxLength(40)]
    public string Color { get; set; } = string.Empty;

    /// <summary>active | pending | suspended</summary>
    [MaxLength(24)]
    public string Status { get; set; } = "active";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class AccidentEntity
{
    [Key]
    public string Id { get; set; } = $"ACC-{DateTime.UtcNow.Year}-{Random.Shared.Next(100, 999)}";

    public DateTime OccurredAt { get; set; } = DateTime.UtcNow;

    [Required, MaxLength(250)]
    public string Location { get; set; } = string.Empty;

    /// <summary>minor | moderate | major | fatal</summary>
    [MaxLength(24)]
    public string Severity { get; set; } = "minor";

    /// <summary>reported | under_review | resolved | closed</summary>
    [MaxLength(24)]
    public string Status { get; set; } = "reported";

    [MaxLength(1500)]
    public string Description { get; set; } = string.Empty;

    [MaxLength(64)]
    public string ReporterId { get; set; } = string.Empty;

    [MaxLength(120)]
    public string ReporterName { get; set; } = string.Empty;

    public double? Latitude { get; set; }
    public double? Longitude { get; set; }

    public int Injuries { get; set; }
    public int VehiclesInvolved { get; set; } = 1;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class RoadHazardEntity
{
    [Key]
    public string Id { get; set; } = $"HZ-{DateTime.UtcNow.Year}-{Random.Shared.Next(100, 999)}";

    /// <summary>pothole | flooding | fallen_tree | roadwork | damaged_sign | poor_lighting</summary>
    [MaxLength(32)]
    public string Type { get; set; } = "pothole";

    [Required, MaxLength(250)]
    public string Location { get; set; } = string.Empty;

    public DateTime ReportedAt { get; set; } = DateTime.UtcNow;

    /// <summary>pending | verified | in_progress | resolved</summary>
    [MaxLength(24)]
    public string Status { get; set; } = "pending";

    /// <summary>low | medium | high</summary>
    [MaxLength(24)]
    public string Severity { get; set; } = "medium";

    [MaxLength(1500)]
    public string Description { get; set; } = string.Empty;

    [MaxLength(120)]
    public string ReportedBy { get; set; } = string.Empty;

    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
}

public class NotificationEntity
{
    [Key]
    public string Id { get; set; } = $"NTF-{Random.Shared.Next(1000, 9999)}";

    [Required, MaxLength(200)]
    public string Title { get; set; } = string.Empty;

    [Required, MaxLength(1500)]
    public string Message { get; set; } = string.Empty;

    /// <summary>emergency | hazard | accident | system</summary>
    [MaxLength(24)]
    public string Type { get; set; } = "system";

    /// <summary>all | drivers | admins</summary>
    [MaxLength(24)]
    public string Audience { get; set; } = "all";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public bool IsRead { get; set; }
}

public class HospitalEntity
{
    [Key]
    public string Id { get; set; } = $"HSP-{Random.Shared.Next(100, 999)}";

    [Required, MaxLength(160)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(64)]
    public string Category { get; set; } = "General";

    [MaxLength(250)]
    public string Address { get; set; } = string.Empty;

    [MaxLength(120)]
    public string Hours { get; set; } = string.Empty;

    /// <summary>Comma-separated services list for lightweight storage.</summary>
    [MaxLength(500)]
    public string ServicesCsv { get; set; } = string.Empty;

    public bool IsEmergencyReady { get; set; }

    [MaxLength(500)]
    public string Note { get; set; } = string.Empty;
}

public class SafetyTipEntity
{
    [Key]
    public string Id { get; set; } = $"TIP-{Random.Shared.Next(100, 999)}";

    [Required, MaxLength(200)]
    public string Title { get; set; } = string.Empty;

    [MaxLength(64)]
    public string Category { get; set; } = "City Driving";

    [MaxLength(600)]
    public string Summary { get; set; } = string.Empty;

    /// <summary>Pipe-separated checklist items.</summary>
    [MaxLength(1500)]
    public string ChecklistPipe { get; set; } = string.Empty;
}

public class DrivingTripEntity
{
    [Key]
    public string Id { get; set; } = $"TRP-{Random.Shared.Next(1000, 9999)}";

    [Required, MaxLength(64)]
    public string UserId { get; set; } = string.Empty;

    [Required, MaxLength(180)]
    public string RouteName { get; set; } = string.Empty;

    public double DistanceKm { get; set; }
    public int DurationMinutes { get; set; }
    public int SafetyNotes { get; set; }
    public DateTime CompletedAt { get; set; } = DateTime.UtcNow;
}

public class EmergencyContactEntity
{
    [Key]
    public string Id { get; set; } = $"EMG-{Random.Shared.Next(100, 999)}";

    [Required, MaxLength(120)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(64)]
    public string Category { get; set; } = "Ambulance";

    [MaxLength(40)]
    public string Phone { get; set; } = string.Empty;

    [MaxLength(250)]
    public string Description { get; set; } = string.Empty;

    public bool IsActive { get; set; } = true;
}

public class SosAlertEntity
{
    [Key]
    public string Id { get; set; } = $"SOS-{Random.Shared.Next(1000, 9999)}";

    [MaxLength(64)]
    public string UserId { get; set; } = string.Empty;

    [MaxLength(120)]
    public string UserName { get; set; } = string.Empty;

    [MaxLength(40)]
    public string UserPhone { get; set; } = string.Empty;

    [MaxLength(32)]
    public string UserRole { get; set; } = "driver";

    [MaxLength(250)]
    public string LocationName { get; set; } = string.Empty;

    public double? Latitude { get; set; }
    public double? Longitude { get; set; }

    /// <summary>active | acknowledged | resolved</summary>
    [MaxLength(24)]
    public string Status { get; set; } = "active";

    public DateTime TriggeredAt { get; set; } = DateTime.UtcNow;
}
