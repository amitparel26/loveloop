import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:love_loop/config/flavors/flavor_values.dart';
import 'package:love_loop/service/auth/auth_service.dart';
import 'package:love_loop/view/auth/otp/otp_verify.dart';
import 'package:love_loop/view/onboarding/profile_setup/profile_setup.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone sign-in end to end on the offline demo data:
///   flutter test integration_test --flavor dev -d <simulator>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('welcome → phone → code → onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await runFlavor(FlavorValues.mock);
    await tester.pumpAndSettle(const Duration(seconds: 3));

    await tester.tap(find.text('Continue with phone number'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), '9876543210');
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(OtpVerifyView), findsOneWidget);
    expect(find.text('We sent a 6-digit code to +919876543210'), findsOneWidget);

    // a wrong code keeps the user here
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(OtpVerifyView), findsOneWidget);

    await tester.enterText(find.byType(TextField), AuthApiService.mockOtp);
    await tester.pump();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // a new number lands on onboarding
    expect(find.byType(ProfileSetupView), findsOneWidget);
  });
}
