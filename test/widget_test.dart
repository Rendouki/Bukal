import 'package:bukal/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first launch: splash, then onboarding', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const BukalApp());
    expect(find.text('Bukal'), findsOneWidget); // splash screen

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Bukal'), findsOneWidget);
    expect(find.text('Begin my journey'), findsOneWidget);
  });

  testWidgets('returning user goes straight to Home with bottom navigation',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'onboarded': true,
      'user_name': 'Ana',
    });

    await tester.pumpWidget(const BukalApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Elders'), findsOneWidget);
    expect(find.text('Gratitude'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Self-Love Journal'), findsOneWidget);
    expect(find.text('Your journal is waiting'), findsOneWidget);
  });
}
