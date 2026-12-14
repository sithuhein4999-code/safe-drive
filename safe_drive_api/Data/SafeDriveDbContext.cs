using Microsoft.EntityFrameworkCore;
using SafeDrive.Api.Models;

namespace SafeDrive.Api.Data;

public class SafeDriveDbContext(DbContextOptions<SafeDriveDbContext> options) : DbContext(options)
{
    public DbSet<UserEntity> Users => Set<UserEntity>();
    public DbSet<VehicleEntity> Vehicles => Set<VehicleEntity>();
    public DbSet<AccidentEntity> Accidents => Set<AccidentEntity>();
    public DbSet<RoadHazardEntity> RoadHazards => Set<RoadHazardEntity>();
    public DbSet<NotificationEntity> Notifications => Set<NotificationEntity>();
    public DbSet<HospitalEntity> Hospitals => Set<HospitalEntity>();
    public DbSet<SafetyTipEntity> SafetyTips => Set<SafetyTipEntity>();
    public DbSet<DrivingTripEntity> DrivingTrips => Set<DrivingTripEntity>();
    public DbSet<EmergencyContactEntity> EmergencyContacts => Set<EmergencyContactEntity>();
    public DbSet<SosAlertEntity> SosAlerts => Set<SosAlertEntity>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<UserEntity>()
            .HasIndex(u => u.Email)
            .IsUnique();

        modelBuilder.Entity<VehicleEntity>()
            .HasIndex(v => v.RegistrationNumber)
            .IsUnique();
    }
}
