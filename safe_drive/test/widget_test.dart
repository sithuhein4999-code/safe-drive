import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/app/app_theme.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/screens/admin/dashboard/admin_dashboard_screen.dart';
import 'package:safe_drive/screens/admin/reports/reports_screen.dart';
import 'package:safe_drive/screens/mobile/announcements/traffic_announcements_screen.dart';
import 'package:safe_drive/screens/mobile/home/home_screen.dart';
import 'package:safe_drive/screens/mobile/nearby_hospitals/nearby_hospitals_screen.dart';
import 'package:safe_drive/screens/mobile/safety_score/safety_score_screen.dart';
import 'package:safe_drive/screens/mobile/safety_tips/safety_tips_screen.dart';

void main() {
  setUp(() {
    AppStrings.language.value = AppLanguage.en;
  });

  testWidgets('narrow entry opens splash and reaches driver sign-in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SafeDriveApp());
    await tester.pump();

    expect(find.text('Smarter roads. Safer journeys.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(
      find.text('Use your Safe Drive driver or public-user account.'),
      findsOneWidget,
    );
    expect(find.text('Open administrator dashboard'), findsOneWidget);
  });

  test('route table registers mobile and administrator destinations', () {
    expect(AppRoutes.routeNames, contains(AppRoutes.home));
    expect(AppRoutes.routeNames, contains(AppRoutes.accidentReport));
    expect(AppRoutes.routeNames, contains(AppRoutes.safetyScore));
    expect(AppRoutes.routeNames, contains(AppRoutes.safetyTips));
    expect(AppRoutes.routeNames, contains(AppRoutes.nearbyHospitals));
    expect(AppRoutes.routeNames, contains(AppRoutes.trafficAnnouncements));
    expect(AppRoutes.routeNames, contains(AppRoutes.adminLogin));
    expect(AppRoutes.routeNames, contains(AppRoutes.adminDashboard));
    expect(AppRoutes.routeNames, contains(AppRoutes.adminReports));
    expect(
      AppRoutes.routeNames.toSet().length,
      AppRoutes.routeNames.length,
    );
  });

  test('shared accident model round-trips API JSON', () {
    final accident = AccidentModel(
      id: 'ACC-TEST-001',
      occurredAt: DateTime(2026, 12, 14, 9, 30),
      location: 'Bago Road, Taungoo',
      severity: AccidentSeverity.moderate,
      status: AccidentStatus.underReview,
      description: 'Serialization test record.',
      injuries: 1,
      vehiclesInvolved: 2,
      createdAt: DateTime(2026, 12, 14, 9, 45),
    );

    final restored = AccidentModel.fromJson(accident.toJson());

    expect(restored.id, accident.id);
    expect(restored.location, accident.location);
    expect(restored.severity, AccidentSeverity.moderate);
    expect(restored.status, AccidentStatus.underReview);
    expect(restored.occurredAt, accident.occurredAt);
    expect(restored.injuries, 1);
  });

  test('notification audience and type parsing tolerate API values', () {
    final notification = NotificationModel.fromJson({
      'id': 'NTF-TEST-001',
      'title': 'Road hazard update',
      'message': 'Sample message',
      'type': 'hazard',
      'audience': 'drivers',
      'createdAt': '2026-12-14T08:15:00.000',
      'isRead': false,
    });

    expect(notification.type, NotificationType.hazard);
    expect(notification.audience, NotificationAudience.drivers);
    expect(notification.isRead, isFalse);
  });

  testWidgets('driver home renders at a narrow phone width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Report accident'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Safe Map'), findsWidgets);
  });

  testWidgets('administrator dashboard renders at desktop width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AdminDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Operations dashboard'), findsOneWidget);
    expect(find.text('Registered drivers'), findsOneWidget);
    expect(find.text('Recent accident reports'), findsOneWidget);
  });

  testWidgets('reports workspace renders without layout overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ReportsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports and analytics'), findsOneWidget);
    expect(find.text('Accident trend report'), findsWidgets);
    expect(find.text('Report catalogue'), findsOneWidget);
  });

  testWidgets('safety tips, nearby hospitals and announcements render cleanly',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const SafetyTipsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Road Safety Tips'), findsOneWidget);
    expect(find.text('Drive smarter in Taungoo'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const NearbyHospitalsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nearby Hospitals'), findsOneWidget);
    expect(find.text('Taungoo General Hospital'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const TrafficAnnouncementsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Traffic Announcements'), findsOneWidget);
    expect(find.text('Recent announcements'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SafetyScoreScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Safety Score'), findsOneWidget);
    expect(find.text('Score breakdown'), findsOneWidget);
  });

  testWidgets('Myanmar locale renders home and admin dashboard without overflow',
      (tester) async {
    AppStrings.language.value = AppLanguage.my;
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('အမြန်လုပ်ဆောင်ချက်များ'), findsOneWidget);
    expect(find.text('ပင်မ'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1440, 1000));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const AdminDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('လုပ်ငန်းဆောင်ရွက်မှု ဒက်ရှ်ဘုတ်'), findsOneWidget);
  });
}
