import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:autism_support_companion/core/state/app_state.dart';
import 'package:autism_support_companion/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash -> Child Visual Login -> Home -> AAC Talk -> Schedule flow',
      timeout: const Timeout(Duration(seconds: 25)),
      (WidgetTester tester) async {
    final appState = AppState();
    await appState.initialize();

    await tester.pumpWidget(
      AutismSupportCompanionApp(
        appState: appState,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    // Screen 1: Splash & Portal Selection
    expect(find.text('Autism Support Companion'), findsOneWidget);
    expect(find.text('Caregiver & Therapist Portal'), findsOneWidget);
    expect(find.text('Quick Sensory Login (Child)'), findsOneWidget);

    // Navigate to Child Visual Login (Screen 4)
    final childBtn = find.text('Quick Sensory Login (Child)');
    await tester.ensureVisible(childBtn);
    await tester.tap(childBtn);
    await tester.pumpAndSettle();
    expect(find.text('Who is playing today?'), findsOneWidget);

    // Verify tapping Enter Home before shapes shows gentle prompt
    final enterHome = find.text('Enter Home');
    await tester.ensureVisible(enterHome);
    await tester.tap(enterHome);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tap your 3 shapes first'), findsOneWidget);

    // Tap Leo's 3-shape visual sequence: Circle -> Triangle -> Star
    for (final shapeLabel in ['Circle', 'Triangle', 'Star']) {
      final shapeFinder = find.text(shapeLabel).last;
      await tester.ensureVisible(shapeFinder);
      await tester.tap(shapeFinder);
      await tester.pump();
    }

    await tester.ensureVisible(enterHome);
    await tester.tap(enterHome);
    await tester.pumpAndSettle();
    expect(find.text('Hi, Leo!'), findsOneWidget);
    expect(find.text('My Routine'), findsOneWidget);
    expect(find.text('Talk to Me'), findsOneWidget);

    // Open AAC Talk Board (Screen 11) via bottom nav
    await tester.tap(find.text('AAC Talk'));
    await tester.pumpAndSettle();
    expect(find.text('AAC Talk Board'), findsOneWidget);

    // Tap AAC cards to build sentence
    await tester.tap(find.text('I want'));
    await tester.pump();
    await tester.tap(find.text('Help'));
    await tester.pump();
    expect(find.byType(Chip), findsNWidgets(2));

    // Open Schedule (Screen 15) via bottom nav
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Schedule"), findsOneWidget);
    expect(find.text('Eat Breakfast'), findsOneWidget);

    // Open Calm Corner (Screen 19) via bottom nav
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    expect(find.text('Calm Corner'), findsOneWidget);
    expect(find.text('Breathe with Me'), findsOneWidget);
  });

  testWidgets('Caregiver login -> Forgot Password -> Dashboard -> Mood Log & PDF',
      timeout: const Timeout(Duration(seconds: 25)),
      (WidgetTester tester) async {
    final appState = AppState();
    await appState.initialize();

    await tester.pumpWidget(
      AutismSupportCompanionApp(
        appState: appState,
        useGoogleFonts: false,
      ),
    );
    await tester.pumpAndSettle();

    final portalBtn = find.text('Caregiver & Therapist Portal');
    await tester.ensureVisible(portalBtn);
    await tester.tap(portalBtn);
    await tester.pumpAndSettle();
    expect(find.text('Caregiver Sign In'), findsOneWidget);

    // Test Forgot Password flow (Screen 5)
    final forgotBtn = find.text('Forgot Password?');
    await tester.ensureVisible(forgotBtn);
    await tester.tap(forgotBtn);
    await tester.pumpAndSettle();
    expect(find.text('Reset Caregiver Access'), findsOneWidget);

    final sendResetBtn = find.text('Send Secure Reset Link');
    await tester.ensureVisible(sendResetBtn);
    await tester.tap(sendResetBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Password reset email sent'), findsOneWidget);

    final returnLogin = find.text('Return to Login');
    await tester.ensureVisible(returnLogin);
    await tester.tap(returnLogin);
    await tester.pumpAndSettle();

    // Sign in to Caregiver Dashboard
    final signInBtn = find.text('Sign In as Caregiver');
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pumpAndSettle();
    expect(find.text('Guardian Dashboard'), findsOneWidget);
    expect(find.text("Today's Schedule Progress"), findsOneWidget);

    // Open Mood & Incident Log
    final fullLogBtn = find.text('Full Log');
    await tester.ensureVisible(fullLogBtn);
    await tester.tap(fullLogBtn);
    await tester.pumpAndSettle();
    expect(find.text('Mood & Incident Log'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
  });
}
