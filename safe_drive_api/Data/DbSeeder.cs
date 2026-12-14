using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Data;

public static class DbSeeder
{
    public static void Seed(SafeDriveDbContext db)
    {
        db.Database.EnsureCreated();

        if (db.Database.IsSqlite())
        {
            db.Database.ExecuteSqlRaw("""
                CREATE TABLE IF NOT EXISTS "DrivingTrips" (
                    "Id" TEXT NOT NULL CONSTRAINT "PK_DrivingTrips" PRIMARY KEY,
                    "UserId" TEXT NOT NULL,
                    "RouteName" TEXT NOT NULL,
                    "DistanceKm" REAL NOT NULL,
                    "DurationMinutes" INTEGER NOT NULL,
                    "SafetyNotes" INTEGER NOT NULL,
                    "CompletedAt" TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS "EmergencyContacts" (
                    "Id" TEXT NOT NULL CONSTRAINT "PK_EmergencyContacts" PRIMARY KEY,
                    "Name" TEXT NOT NULL,
                    "Category" TEXT NOT NULL,
                    "Phone" TEXT NOT NULL,
                    "Description" TEXT NOT NULL,
                    "IsActive" INTEGER NOT NULL
                );
                CREATE TABLE IF NOT EXISTS "SosAlerts" (
                    "Id" TEXT NOT NULL CONSTRAINT "PK_SosAlerts" PRIMARY KEY,
                    "UserId" TEXT NOT NULL,
                    "UserName" TEXT NOT NULL,
                    "UserPhone" TEXT NOT NULL,
                    "UserRole" TEXT NOT NULL,
                    "LocationName" TEXT NOT NULL,
                    "Latitude" REAL NULL,
                    "Longitude" REAL NULL,
                    "Status" TEXT NOT NULL,
                    "TriggeredAt" TEXT NOT NULL
                );
                """);

            // Safe column additions for existing local SQLite databases
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Users" ADD COLUMN "EmergencyContact" TEXT NOT NULL DEFAULT '';"""); } catch { }
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Users" ADD COLUMN "DriverLicenseImageUrl" TEXT NOT NULL DEFAULT '';"""); } catch { }
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Users" ADD COLUMN "DriverLicenseBackImageUrl" TEXT NOT NULL DEFAULT '';"""); } catch { }
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Vehicles" ADD COLUMN "VehicleLicenseNumber" TEXT NOT NULL DEFAULT '';"""); } catch { }
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Vehicles" ADD COLUMN "VehicleLicenseImageUrl" TEXT NOT NULL DEFAULT '';"""); } catch { }
            try { db.Database.ExecuteSqlRaw("""ALTER TABLE "Vehicles" ADD COLUMN "VehicleLicenseBackImageUrl" TEXT NOT NULL DEFAULT '';"""); } catch { }
        }

        if (!db.Users.Any())
        {
            var hasher = new PasswordHasher<UserEntity>();

            var driver = new UserEntity
            {
                Id = "USR-1001",
                FullName = "Aung Min Khant",
                Email = "aung.min@example.com",
                Phone = "+95 9 555 0101",
                Role = "driver",
                Status = "active",
                Address = "Kandawgyi Road, Taungoo",
                LicenseNumber = "BGO-DRV-008412",
                IsVerified = true,
                CreatedAt = new DateTime(2025, 4, 12, 0, 0, 0, DateTimeKind.Utc),
            };
            driver.PasswordHash = hasher.HashPassword(driver, "SafeDrive123!");

            var publicUser = new UserEntity
            {
                Id = "USR-1002",
                FullName = "Thiri Hlaing",
                Email = "thiri.hlaing@example.com",
                Phone = "+95 9 555 0102",
                Role = "public_user",
                Status = "active",
                Address = "Bago Road, Taungoo",
                IsVerified = true,
                CreatedAt = new DateTime(2025, 6, 4, 0, 0, 0, DateTimeKind.Utc),
            };
            publicUser.PasswordHash = hasher.HashPassword(publicUser, "SafeDrive123!");

            var admin = new UserEntity
            {
                Id = "USR-1006",
                FullName = "Su Myat Noe",
                Email = "admin@safedrive.example.com",
                Phone = "+95 9 555 0106",
                Role = "admin",
                Status = "active",
                Address = "Taungoo Municipal Office",
                IsVerified = true,
                CreatedAt = new DateTime(2025, 1, 20, 0, 0, 0, DateTimeKind.Utc),
            };
            admin.PasswordHash = hasher.HashPassword(admin, "AdminSafe123!");

            db.Users.AddRange(driver, publicUser, admin);
        }

        if (!db.Vehicles.Any())
        {
            db.Vehicles.AddRange(
                new VehicleEntity
                {
                    Id = "VEH-2001",
                    UserId = "USR-1001",
                    RegistrationNumber = "BGO-4K-7821",
                    Make = "Toyota",
                    Model = "Vitz",
                    Year = 2019,
                    Type = "car",
                    Color = "Silver",
                    Status = "active",
                    CreatedAt = new DateTime(2025, 4, 15, 0, 0, 0, DateTimeKind.Utc),
                },
                new VehicleEntity
                {
                    Id = "VEH-2002",
                    UserId = "USR-1002",
                    RegistrationNumber = "BGO-2M-3310",
                    Make = "Honda",
                    Model = "Click 125i",
                    Year = 2022,
                    Type = "motorcycle",
                    Color = "Blue",
                    Status = "active",
                    CreatedAt = new DateTime(2025, 7, 1, 0, 0, 0, DateTimeKind.Utc),
                }
            );
        }

        if (!db.Accidents.Any())
        {
            db.Accidents.AddRange(
                new AccidentEntity
                {
                    Id = "ACC-2026-054",
                    OccurredAt = new DateTime(2026, 12, 13, 15, 20, 0, DateTimeKind.Utc),
                    Location = "Bago Road & Station Junction, Taungoo",
                    Severity = "moderate",
                    Status = "under_review",
                    Description = "Two-vehicle side impact near the market turn.",
                    ReporterId = "USR-1001",
                    ReporterName = "Aung Min Khant",
                    Injuries = 1,
                    VehiclesInvolved = 2,
                    CreatedAt = new DateTime(2026, 12, 13, 15, 40, 0, DateTimeKind.Utc),
                },
                new AccidentEntity
                {
                    Id = "ACC-2026-053",
                    OccurredAt = new DateTime(2026, 12, 10, 8, 45, 0, DateTimeKind.Utc),
                    Location = "Taungoo Bypass, North Approach",
                    Severity = "minor",
                    Status = "resolved",
                    Description = "Low-speed rear fender bump during morning congestion.",
                    ReporterId = "USR-1002",
                    ReporterName = "Thiri Hlaing",
                    Injuries = 0,
                    VehiclesInvolved = 2,
                    CreatedAt = new DateTime(2026, 12, 10, 9, 0, 0, DateTimeKind.Utc),
                }
            );
        }

        if (!db.RoadHazards.Any())
        {
            db.RoadHazards.AddRange(
                new RoadHazardEntity
                {
                    Id = "HZ-2026-116",
                    Type = "pothole",
                    Location = "Bago Road, near Central Market",
                    ReportedAt = new DateTime(2026, 12, 13, 10, 0, 0, DateTimeKind.Utc),
                    Status = "verified",
                    Severity = "high",
                    Description = "Deep pothole in the left lane causing sudden swerving.",
                    ReportedBy = "Aung Min Khant",
                },
                new RoadHazardEntity
                {
                    Id = "HZ-2026-115",
                    Type = "roadwork",
                    Location = "Taungoo Bypass, near Industrial Zone",
                    ReportedAt = new DateTime(2026, 12, 10, 7, 30, 0, DateTimeKind.Utc),
                    Status = "verified",
                    Severity = "medium",
                    Description = "Lane narrowing due to scheduled resurfacing work.",
                    ReportedBy = "Zaw Lin",
                },
                new RoadHazardEntity
                {
                    Id = "HZ-2026-114",
                    Type = "damaged_sign",
                    Location = "Shwe Oo Daung Road",
                    ReportedAt = new DateTime(2026, 12, 8, 13, 5, 0, DateTimeKind.Utc),
                    Status = "pending",
                    Severity = "low",
                    Description = "Direction sign is bent and difficult to read at night.",
                    ReportedBy = "Nandar Win",
                }
            );
        }

        if (!db.Notifications.Any())
        {
            db.Notifications.AddRange(
                new NotificationEntity
                {
                    Id = "NTF-3001",
                    Title = "Safety drill scheduled",
                    Message = "A road-safety awareness drill is planned for the Taungoo municipal area.",
                    Type = "emergency",
                    Audience = "all",
                    CreatedAt = new DateTime(2026, 12, 14, 8, 15, 0, DateTimeKind.Utc),
                    IsRead = false,
                },
                new NotificationEntity
                {
                    Id = "NTF-3002",
                    Title = "High-severity pothole verified",
                    Message = "A reported pothole on Bago Road has been verified by the road-safety team.",
                    Type = "hazard",
                    Audience = "drivers",
                    CreatedAt = new DateTime(2026, 12, 13, 17, 5, 0, DateTimeKind.Utc),
                    IsRead = false,
                }
            );
        }

        if (!db.Hospitals.Any())
        {
            db.Hospitals.AddRange(
                new HospitalEntity
                {
                    Id = "HSP-01",
                    Name = "Taungoo General Hospital",
                    Category = "24/7 Emergency",
                    Address = "Hospital Road, Central Ward, Taungoo",
                    Hours = "Open 24 hours (Emergency & Trauma)",
                    ServicesCsv = "24/7 Emergency,Trauma Care,Ambulance Bay",
                    IsEmergencyReady = true,
                    Note = "Primary regional public hospital in Taungoo.",
                },
                new HospitalEntity
                {
                    Id = "HSP-02",
                    Name = "Bago Road Medical Centre",
                    Category = "24/7 Emergency",
                    Address = "Bago Road, Near Main Junction, Taungoo",
                    Hours = "Open 24 hours",
                    ServicesCsv = "Urgent Care,X-Ray,Pharmacy",
                    IsEmergencyReady = true,
                    Note = "Private medical centre along Bago Road.",
                },
                new HospitalEntity
                {
                    Id = "HSP-03",
                    Name = "Kandawgyi Community Clinic",
                    Category = "Clinic",
                    Address = "Kandawgyi Road, Near Municipal Park, Taungoo",
                    Hours = "07:00 AM - 09:00 PM",
                    ServicesCsv = "First Aid,Outpatient Care,Minor Injuries",
                    IsEmergencyReady = false,
                    Note = "Community outpatient clinic.",
                }
            );
        }

        if (!db.SafetyTips.Any())
        {
            db.SafetyTips.AddRange(
                new SafetyTipEntity
                {
                    Id = "TIP-01",
                    Title = "Maintain a 3-second following distance",
                    Category = "City Driving",
                    Summary = "Leave enough braking space on Bago Road and near busy Taungoo markets.",
                    ChecklistPipe = "Increase gap to 5 seconds when roads are wet.|Watch two vehicles ahead.|Avoid tailgating heavy trucks.",
                },
                new SafetyTipEntity
                {
                    Id = "TIP-02",
                    Title = "Safe driving during monsoon and standing water",
                    Category = "Monsoon & Rain",
                    Summary = "Heavy rain reduces tyre grip and hides deep potholes along Thiri Road.",
                    ChecklistPipe = "Never drive fast through deep puddles.|Turn on low-beam headlights.|Check wipers and tyre tread.",
                }
            );
        }

        if (!db.DrivingTrips.Any())
        {
            db.DrivingTrips.AddRange(
                new DrivingTripEntity
                {
                    Id = "TRP-4001",
                    UserId = "USR-1001",
                    RouteName = "Bago Road • Town loop",
                    DistanceKm = 8.4,
                    DurationMinutes = 22,
                    SafetyNotes = 1,
                    CompletedAt = new DateTime(2026, 12, 13, 9, 15, 0, DateTimeKind.Utc),
                },
                new DrivingTripEntity
                {
                    Id = "TRP-4002",
                    UserId = "USR-1001",
                    RouteName = "Taungoo → Yedashe",
                    DistanceKm = 24.1,
                    DurationMinutes = 38,
                    SafetyNotes = 0,
                    CompletedAt = new DateTime(2026, 12, 11, 14, 30, 0, DateTimeKind.Utc),
                },
                new DrivingTripEntity
                {
                    Id = "TRP-4003",
                    UserId = "USR-1001",
                    RouteName = "Kandawgyi Road",
                    DistanceKm = 5.2,
                    DurationMinutes = 15,
                    SafetyNotes = 0,
                    CompletedAt = new DateTime(2026, 12, 9, 8, 0, 0, DateTimeKind.Utc),
                }
            );
        }

        if (!db.EmergencyContacts.Any())
        {
            db.EmergencyContacts.AddRange(
                new EmergencyContactEntity
                {
                    Id = "EMG-101",
                    Name = "Taungoo Ambulance Service",
                    Category = "Ambulance",
                    Phone = "192 (Taungoo Emergency Desk)",
                    Description = "24/7 medical emergency response across Taungoo.",
                    IsActive = true,
                },
                new EmergencyContactEntity
                {
                    Id = "EMG-102",
                    Name = "Taungoo Traffic Police",
                    Category = "Police",
                    Phone = "199 (Traffic Incident Line)",
                    Description = "Traffic collision response and road clearance.",
                    IsActive = true,
                },
                new EmergencyContactEntity
                {
                    Id = "EMG-103",
                    Name = "Highway Road Rescue Team",
                    Category = "Rescue",
                    Phone = "+95 9 555 0199",
                    Description = "Vehicle breakdown and bypass recovery support.",
                    IsActive = true,
                }
            );
        }

        db.SaveChanges();
    }
}
