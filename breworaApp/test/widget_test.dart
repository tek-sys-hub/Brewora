import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:brewora_app/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Brewora admin splash navigates to dashboard, staff panel, and tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BreworaApp());

    // Splash screen renders
    expect(find.text('Brewora'), findsOneWidget);
    expect(find.text('Restaurant Management'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Navigate to Admin Dashboard
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Admin'), findsOneWidget);
    expect(find.text('NPR 24,750'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Staff'), findsOneWidget);

    // Open full Staff Management screen via View More
    await tester.ensureVisible(find.text('View More'));
    await tester.tap(find.text('View More'));
    await tester.pumpAndSettle();
    expect(find.text('Staff Management'), findsOneWidget);
    expect(find.text('Kitchen Staff'), findsOneWidget);

    // Navigate back to Dashboard
    await tester.tap(find.byKey(const Key('staff_back_button')));
    await tester.pumpAndSettle();

    // Switch to Orders tab via bottom nav
    await tester.tap(find.text('Orders').last);
    await tester.pumpAndSettle();
    expect(find.text('Table T3'), findsOneWidget);

    // Switch to Tables tab via bottom nav
    await tester.tap(find.text('Tables').last);
    await tester.pumpAndSettle();
    expect(find.text('T1'), findsOneWidget);

    // Switch to Menu tab via bottom nav
    await tester.tap(find.text('Menu').last);
    await tester.pumpAndSettle();
    expect(find.text('Menu Management'), findsOneWidget);

    // Switch to More tab via bottom nav
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    expect(find.text('Reports'), findsWidgets);
    expect(find.text('Staff Management'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
