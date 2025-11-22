
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:murshid_mureed_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App starts and shows login screen', (WidgetTester tester) async {
    // Start the app.
    app.main();
    await tester.pumpAndSettle();

    // Wait for the login screen to appear.
    await tester.pumpAndSettle();

    // Verify that the login screen is shown by looking for its title.
    expect(find.text('Login'), findsOneWidget);

    // Verify the presence of input fields and buttons.
    expect(find.byType(TextFormField), findsNWidgets(2)); // Email and Password
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.text("Don't have an account? Sign up"), findsOneWidget);
  });
}
