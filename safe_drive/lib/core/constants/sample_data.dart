import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';

/// Deterministic preview records for UI development.
///
/// These values are **not** loaded from a live backend and must never be
/// confused with production road-safety information. They are centralised so
/// mobile and admin screens remain visually consistent until the ASP.NET Core
/// Web API is available.
abstract final class SampleData {
  static final DateTime referenceDate = DateTime(2026, 12, 14, 9, 30);

  // Aggregate preview values (dashboard cards only).
  static const int registeredDrivers = 1284;
  static const int registeredVehicles = 846;
  static const int accidentsThisMonth = 12;
  static const int activeHazardCount = 7;

  static const List<String> monthLabels = [
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const List<int> monthlyAccidents = [18, 14, 21, 12, 16, 9];

  static const Map<HazardType, int> hazardDistribution = {
    HazardType.pothole: 34,
    HazardType.flooding: 18,
    HazardType.fallenTree: 12,
    HazardType.roadwork: 16,
    HazardType.damagedSign: 9,
    HazardType.poorLighting: 11,
  };

  static const List<String> safetyTips = [
    'Keep a safe following distance, especially when the road is wet.',
    'Reduce speed near schools, markets and busy junctions in Taungoo.',
    'Never use a phone while driving. Pull over in a safe place first.',
    'Check tyres, brakes and lights before long inter-town journeys.',
  ];

  static final UserModel currentUser = UserModel(
    id: 'USR-1001',
    fullName: 'Aung Min Khant',
    email: 'aung.min@example.com',
    phone: '+95 9 555 0101',
    role: UserRole.driver,
    status: AccountStatus.active,
    address: 'Kandawgyi Road, Taungoo',
    licenseNumber: 'BGO-DRV-008412',
    createdAt: DateTime(2025, 4, 12),
    isVerified: true,
  );

  static final UserModel adminUser = UserModel(
    id: 'USR-1006',
    fullName: 'Su Myat Noe',
    email: 'admin@safedrive.example.com',
    phone: '+95 9 555 0106',
    role: UserRole.admin,
    status: AccountStatus.active,
    address: 'Taungoo Municipal Office',
    createdAt: DateTime(2025, 1, 20),
    isVerified: true,
  );

  static final List<UserModel> users = [
    currentUser,
    UserModel(
      id: 'USR-1002',
      fullName: 'Thiri Hlaing',
      email: 'thiri.hlaing@example.com',
      phone: '+95 9 555 0102',
      role: UserRole.publicUser,
      status: AccountStatus.active,
      address: 'Shwe Oo Daung Road, Taungoo',
      createdAt: DateTime(2025, 6, 3),
      isVerified: true,
    ),
    UserModel(
      id: 'USR-1003',
      fullName: 'Zaw Lin',
      email: 'zaw.lin@example.com',
      phone: '+95 9 555 0103',
      role: UserRole.driver,
      status: AccountStatus.suspended,
      address: 'Nga Pyaw Taw Street, Taungoo',
      licenseNumber: 'BGO-DRV-009117',
      createdAt: DateTime(2025, 2, 18),
      isVerified: true,
    ),
    UserModel(
      id: 'USR-1004',
      fullName: 'Nandar Win',
      email: 'nandar.win@example.com',
      phone: '+95 9 555 0104',
      role: UserRole.driver,
      status: AccountStatus.pending,
      address: 'Taungoo Bypass',
      licenseNumber: 'BGO-DRV-010028',
      createdAt: DateTime(2026, 10, 2),
    ),
    UserModel(
      id: 'USR-1005',
      fullName: 'Min Khant Aung',
      email: 'min.khant@example.com',
      phone: '+95 9 555 0105',
      role: UserRole.publicUser,
      status: AccountStatus.inactive,
      address: 'Thiri Road, Taungoo',
      createdAt: DateTime(2025, 9, 21),
    ),
    adminUser,
    UserModel(
      id: 'USR-1007',
      fullName: 'Thet Paing',
      email: 'thet.paing@example.com',
      phone: '+95 9 555 0107',
      role: UserRole.emergencyResponder,
      status: AccountStatus.active,
      address: 'Taungoo Fire Services',
      createdAt: DateTime(2025, 3, 8),
      isVerified: true,
    ),
  ];

  static final List<VehicleModel> vehicles = [
    VehicleModel(
      id: 'VEH-2001',
      ownerId: currentUser.id,
      ownerName: currentUser.fullName,
      registrationNumber: 'BGO 2A/4512',
      make: 'Toyota',
      model: 'Probox',
      year: 2018,
      type: VehicleType.car,
      color: 'Silver',
      status: VehicleStatus.active,
      createdAt: DateTime(2025, 4, 12),
    ),
    VehicleModel(
      id: 'VEH-2002',
      ownerId: 'USR-1002',
      ownerName: 'Thiri Hlaing',
      registrationNumber: 'BGO 6B/7781',
      make: 'Honda',
      model: 'Click',
      year: 2021,
      type: VehicleType.motorcycle,
      color: 'Black',
      status: VehicleStatus.active,
      createdAt: DateTime(2025, 6, 5),
    ),
    VehicleModel(
      id: 'VEH-2003',
      ownerId: 'USR-1003',
      ownerName: 'Zaw Lin',
      registrationNumber: 'BGO 3C/2094',
      make: 'Mitsubishi',
      model: 'L300',
      year: 2016,
      type: VehicleType.truck,
      color: 'White',
      status: VehicleStatus.suspended,
      createdAt: DateTime(2025, 2, 20),
    ),
    VehicleModel(
      id: 'VEH-2004',
      ownerId: 'USR-1004',
      ownerName: 'Nandar Win',
      registrationNumber: 'BGO 4D/6620',
      make: 'Suzuki',
      model: 'Swift',
      year: 2020,
      type: VehicleType.car,
      color: 'Blue',
      status: VehicleStatus.pending,
      createdAt: DateTime(2026, 10, 2),
    ),
    VehicleModel(
      id: 'VEH-2005',
      ownerId: 'USR-1005',
      ownerName: 'Min Khant Aung',
      registrationNumber: 'BGO 5E/1108',
      make: 'Toyota',
      model: 'Hiace',
      year: 2015,
      type: VehicleType.bus,
      color: 'White',
      status: VehicleStatus.active,
      createdAt: DateTime(2025, 9, 24),
    ),
    VehicleModel(
      id: 'VEH-2006',
      ownerId: 'USR-1002',
      ownerName: 'Thiri Hlaing',
      registrationNumber: 'BGO 7F/3345',
      make: 'Proton',
      model: 'Saga',
      year: 2019,
      type: VehicleType.taxi,
      color: 'Red',
      status: VehicleStatus.active,
      createdAt: DateTime(2025, 11, 11),
    ),
  ];

  static final VehicleModel currentVehicle = vehicles.first;

  static final List<AccidentModel> accidents = [
    AccidentModel(
      id: 'ACC-2026-054',
      occurredAt: DateTime(2026, 12, 13, 17, 40),
      location: 'Bago Road, near Taungoo Junction',
      severity: AccidentSeverity.moderate,
      status: AccidentStatus.underReview,
      description:
          'Two vehicles collided while merging near the junction. Sample '
          'record for dashboard layout preview.',
      reporterId: currentUser.id,
      reporterName: currentUser.fullName,
      injuries: 2,
      vehiclesInvolved: 2,
      createdAt: DateTime(2026, 12, 13, 17, 52),
    ),
    AccidentModel(
      id: 'ACC-2026-053',
      occurredAt: DateTime(2026, 12, 12, 8, 15),
      location: 'Taungoo–Yedashe Road, km 3',
      severity: AccidentSeverity.minor,
      status: AccidentStatus.resolved,
      description: 'Motorcycle slipped on a wet section of road. Sample data.',
      reporterName: 'Thiri Hlaing',
      injuries: 0,
      vehiclesInvolved: 1,
      createdAt: DateTime(2026, 12, 12, 8, 23),
    ),
    AccidentModel(
      id: 'ACC-2026-052',
      occurredAt: DateTime(2026, 12, 11, 19, 5),
      location: 'Shwe Oo Daung Road',
      severity: AccidentSeverity.major,
      status: AccidentStatus.underReview,
      description:
          'Collision at an unlit intersection. Sample record for preview.',
      reporterName: 'Min Khant Aung',
      injuries: 1,
      vehiclesInvolved: 2,
      createdAt: DateTime(2026, 12, 11, 19, 18),
    ),
    AccidentModel(
      id: 'ACC-2026-051',
      occurredAt: DateTime(2026, 12, 9, 14, 30),
      location: 'Taungoo Bypass, near Industrial Zone',
      severity: AccidentSeverity.minor,
      status: AccidentStatus.closed,
      description: 'Minor side impact with no injuries. Sample data.',
      reporterName: 'Zaw Lin',
      injuries: 0,
      vehiclesInvolved: 2,
      createdAt: DateTime(2026, 12, 9, 14, 42),
    ),
    AccidentModel(
      id: 'ACC-2026-050',
      occurredAt: DateTime(2026, 12, 7, 6, 50),
      location: 'Nga Pyaw Taw Street',
      severity: AccidentSeverity.moderate,
      status: AccidentStatus.resolved,
      description: 'Vehicle struck a roadside barrier. Sample data.',
      reporterName: 'Nandar Win',
      injuries: 1,
      vehiclesInvolved: 1,
      createdAt: DateTime(2026, 12, 7, 7, 1),
    ),
    AccidentModel(
      id: 'ACC-2026-049',
      occurredAt: DateTime(2026, 12, 4, 22, 10),
      location: 'Yangon–Mandalay Highway, Taungoo segment',
      severity: AccidentSeverity.fatal,
      status: AccidentStatus.underReview,
      description:
          'Serious highway collision. Preview record; not a real incident.',
      reporterName: 'Highway patrol (sample)',
      injuries: 1,
      vehiclesInvolved: 2,
      createdAt: DateTime(2026, 12, 4, 22, 26),
    ),
  ];

  static final List<RoadHazardModel> hazards = [
    RoadHazardModel(
      id: 'HZ-2026-118',
      type: HazardType.pothole,
      location: 'Bago Road, near Oo Daung Bridge',
      reportedAt: DateTime(2026, 12, 13, 16, 20),
      status: HazardStatus.pending,
      severity: HazardSeverity.high,
      description:
          'Deep pothole in the left lane. Sample record used for UI preview.',
      reportedBy: currentUser.fullName,
    ),
    RoadHazardModel(
      id: 'HZ-2026-117',
      type: HazardType.flooding,
      location: 'Thiri Road, low-lying section',
      reportedAt: DateTime(2026, 12, 12, 9, 10),
      status: HazardStatus.verified,
      severity: HazardSeverity.medium,
      description: 'Standing water after heavy rain reduces tyre grip.',
      reportedBy: 'Thiri Hlaing',
    ),
    RoadHazardModel(
      id: 'HZ-2026-116',
      type: HazardType.fallenTree,
      location: 'Taungoo–Yedashe Road, km 3',
      reportedAt: DateTime(2026, 12, 11, 18, 45),
      status: HazardStatus.inProgress,
      severity: HazardSeverity.high,
      description: 'Tree partially blocking the southbound lane.',
      reportedBy: 'Min Khant Aung',
    ),
    RoadHazardModel(
      id: 'HZ-2026-115',
      type: HazardType.roadwork,
      location: 'Taungoo Bypass, near Industrial Zone',
      reportedAt: DateTime(2026, 12, 10, 7, 30),
      status: HazardStatus.verified,
      severity: HazardSeverity.medium,
      description: 'Lane narrowing due to scheduled resurfacing work.',
      reportedBy: 'Zaw Lin',
    ),
    RoadHazardModel(
      id: 'HZ-2026-114',
      type: HazardType.damagedSign,
      location: 'Shwe Oo Daung Road',
      reportedAt: DateTime(2026, 12, 8, 13, 5),
      status: HazardStatus.pending,
      severity: HazardSeverity.low,
      description: 'Direction sign is bent and difficult to read at night.',
      reportedBy: 'Nandar Win',
    ),
    RoadHazardModel(
      id: 'HZ-2026-113',
      type: HazardType.poorLighting,
      location: 'Nga Pyaw Taw Street',
      reportedAt: DateTime(2026, 12, 5, 20, 30),
      status: HazardStatus.resolved,
      severity: HazardSeverity.medium,
      description: 'Street light outage reported and subsequently repaired.',
      reportedBy: 'Thiri Hlaing',
    ),
  ];

  static final List<NotificationModel> notifications = [
    NotificationModel(
      id: 'NTF-3001',
      title: 'Safety drill scheduled',
      message:
          'A road-safety awareness drill is planned for the Taungoo municipal '
          'area. This is a sample notification.',
      type: NotificationType.emergency,
      audience: NotificationAudience.all,
      createdAt: DateTime(2026, 12, 14, 8, 15),
    ),
    NotificationModel(
      id: 'NTF-3002',
      title: 'High-severity pothole verified',
      message:
          'A reported pothole on Bago Road has been verified by the road-safety '
          'team.',
      type: NotificationType.hazard,
      audience: NotificationAudience.drivers,
      createdAt: DateTime(2026, 12, 13, 17, 5),
    ),
    NotificationModel(
      id: 'NTF-3003',
      title: 'Accident report updated',
      message: 'Report ACC-2026-054 is now under review.',
      type: NotificationType.accident,
      audience: NotificationAudience.admins,
      createdAt: DateTime(2026, 12, 13, 16, 40),
    ),
    NotificationModel(
      id: 'NTF-3004',
      title: 'Safe Drive pilot in Taungoo',
      message:
          'Welcome to the Safe Drive preview. Live data services will be '
          'connected through the municipal API.',
      type: NotificationType.system,
      audience: NotificationAudience.all,
      createdAt: DateTime(2026, 12, 12, 10, 0),
    ),
    NotificationModel(
      id: 'NTF-3005',
      title: 'Flooding cleared',
      message: 'The earlier flooding report on Thiri Road has been resolved.',
      type: NotificationType.hazard,
      audience: NotificationAudience.drivers,
      createdAt: DateTime(2026, 12, 11, 15, 20),
      isRead: true,
    ),
  ];

  static final List<NotificationModel> unreadNotifications = notifications
      .where((notification) => !notification.isRead)
      .toList(growable: false);

  static const List<SafetyTipRecord> safetyTipGuides = [
    SafetyTipRecord(
      id: 'TIP-01',
      title: 'Maintain a 3-second following distance',
      category: 'City Driving',
      summary:
          'Leave enough braking space on Bago Road and near busy Taungoo '
          'markets so sudden stops never cause rear-end collisions.',
      checklist: [
        'Increase gap to 5 seconds when roads are wet or muddy.',
        'Watch two vehicles ahead to anticipate sudden braking.',
        'Avoid tailgating heavy trucks and highway buses.',
      ],
    ),
    SafetyTipRecord(
      id: 'TIP-02',
      title: 'Slow down near schools and market junctions',
      category: 'City Driving',
      summary:
          'Keep speed under 30 km/h around schools, pedestrian crossings and '
          'morning market hours.',
      checklist: [
        'Scan both roadsides for pedestrians and bicycles.',
        'Yield early at unmarked intersections.',
        'Keep headlights dipped during low-visibility mornings.',
      ],
    ),
    SafetyTipRecord(
      id: 'TIP-03',
      title: 'Safe driving during monsoon and standing water',
      category: 'Monsoon & Rain',
      summary:
          'Heavy rain reduces tyre grip and hides deep potholes along Thiri '
          'Road and low-lying stretches.',
      checklist: [
        'Never drive fast through deep puddles—test brakes lightly after.',
        'Turn on low-beam headlights so oncoming traffic can see you.',
        'Check wiper blades and tyre tread before rainy season trips.',
      ],
    ),
    SafetyTipRecord(
      id: 'TIP-04',
      title: 'Night visibility and glare control',
      category: 'Night Safety',
      summary:
          'Unlit stretches such as Nga Pyaw Taw Street require lower speeds '
          'and clean windscreens.',
      checklist: [
        'Dip high beams promptly when approaching oncoming vehicles.',
        'Keep windscreens and mirrors clean to reduce headlight glare.',
        'Watch for unlit bicycles, carts and pedestrians at the road edge.',
      ],
    ),
    SafetyTipRecord(
      id: 'TIP-05',
      title: 'Helmet and lane discipline for motorcycles',
      category: 'Motorcycles',
      summary:
          'Always wear a fastened helmet and stay visible out of larger '
          'vehicles\' blind spots.',
      checklist: [
        'Fasten chin straps properly before every ride, even short trips.',
        'Use turn signals early before crossing lanes or turning.',
        'Wear bright or reflective gear after sunset.',
      ],
    ),
    SafetyTipRecord(
      id: 'TIP-06',
      title: 'First 60 seconds after a roadside breakdown',
      category: 'Emergency',
      summary:
          'Protect passengers first and make your vehicle visible to oncoming '
          'drivers on the Taungoo Bypass.',
      checklist: [
        'Turn on hazard lights immediately and pull onto the shoulder.',
        'Move passengers away from live traffic lanes.',
        'Place a warning triangle well behind the vehicle when safe.',
      ],
    ),
  ];

  static const List<HospitalRecord> nearbyHospitals = [
    HospitalRecord(
      id: 'HSP-01',
      name: 'Taungoo General Hospital',
      category: '24/7 Emergency',
      address: 'Hospital Road, Central Ward, Taungoo',
      hours: 'Open 24 hours (Emergency & Trauma)',
      services: ['24/7 Emergency', 'Trauma Care', 'Ambulance Bay'],
      isEmergencyReady: true,
      note: 'Primary regional public hospital (sample preview entry).',
    ),
    HospitalRecord(
      id: 'HSP-02',
      name: 'Kandawgyi Community Clinic',
      category: 'Clinic',
      address: 'Kandawgyi Road, Near Municipal Park, Taungoo',
      hours: '07:00 AM – 09:00 PM',
      services: ['First Aid', 'Outpatient Care', 'Minor Injuries'],
      isEmergencyReady: false,
      note: 'Community outpatient clinic (sample preview entry).',
    ),
    HospitalRecord(
      id: 'HSP-03',
      name: 'Bago Road Medical Centre',
      category: '24/7 Emergency',
      address: 'Bago Road, Near Main Junction, Taungoo',
      hours: 'Open 24 hours',
      services: ['Urgent Care', 'X-Ray', 'Pharmacy'],
      isEmergencyReady: true,
      note: 'Private medical centre along Bago Road (sample preview entry).',
    ),
    HospitalRecord(
      id: 'HSP-04',
      name: 'Shwe Oo Daung Health Station',
      category: 'General',
      address: 'Shwe Oo Daung Road, East Taungoo',
      hours: '08:00 AM – 06:00 PM',
      services: ['General Medicine', 'Wound Dressing', 'Referrals'],
      isEmergencyReady: false,
      note: 'Local health station for non-critical care (sample preview entry).',
    ),
    HospitalRecord(
      id: 'HSP-05',
      name: 'Taungoo Bypass Rescue Clinic',
      category: '24/7 Emergency',
      address: 'Taungoo Bypass, Industrial Zone Approach',
      hours: 'Open 24 hours (Highway Support)',
      services: ['Roadside Trauma', 'Stabilization', 'Ambulance Transfer'],
      isEmergencyReady: true,
      note: 'Highway-side emergency clinic (sample preview entry).',
    ),
  ];
}

class SafetyTipRecord {
  const SafetyTipRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.checklist,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final List<String> checklist;
}

class HospitalRecord {
  const HospitalRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.hours,
    required this.services,
    required this.isEmergencyReady,
    required this.note,
  });

  final String id;
  final String name;
  final String category;
  final String address;
  final String hours;
  final List<String> services;
  final bool isEmergencyReady;
  final String note;
}
