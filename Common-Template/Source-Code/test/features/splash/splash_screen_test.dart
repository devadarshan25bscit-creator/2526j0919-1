import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/core/constants/app_constants.dart';
import 'package:formly/shared/widgets/formly_logo.dart';

void main() {
  testWidgets('Splash screen shows Formly branding and opens onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const FormlyApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(FormlyLogoMark), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
    expect(find.text(AppConstants.appTrustBadge), findsOneWidget);

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.text('Smart forms, cleanly organized'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
