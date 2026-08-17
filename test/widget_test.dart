
import 'package:flutter_test/flutter_test.dart';
import 'package:dondoni/app.dart';

void main() {
  testWidgets('Onboarding screens navigation smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that WelcomePage is showing and contains 'Get Started' button text.
    expect(find.text('Get Started'), findsOneWidget);

    // Tap the 'Get Started' button to navigate to SignInPage.
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Verify that the SignInPage has loaded and contains the 'Sign in' text.
    expect(find.text('Sign in'), findsWidgets);
  });
}
