
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:murshid_mureed_app/app/screens/login_screen.dart';
import 'package:murshid_mureed_app/app/services/auth_service.dart';
import 'package:murshid_mureed_app/firebase_options.dart';
import 'package:murshid_mureed_app/widgets/text_field.dart';
import 'package:provider/provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  testWidgets('Login screen UI test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>(create: (_) => AuthService()),
        ],
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify that the login screen is shown by looking for its title.
    expect(find.text('Login'), findsNWidgets(2));

    // Verify the presence of input fields and buttons.
    expect(find.byType(CustomTextField), findsNWidgets(2)); // Email and Password
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.text("Don't have an account? Sign up"), findsOneWidget);
  });
}
