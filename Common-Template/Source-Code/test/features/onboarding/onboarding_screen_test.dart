import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';

void main() {
  testWidgets('Onboarding walks through all 3 slides and enters workspace', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.onboarding),
    );
    await tester.pumpAndSettle();

    // Slide 1: What Formly is
    expect(find.text('Smart forms, cleanly organized'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 2: Benefits
    expect(find.text('Faster reviews, better clarity'), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 3: How to understand forms
    expect(find.text('Understand every form at a glance'), findsOneWidget);
    expect(find.text('Step 3 of 3'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Form Workspace'), findsOneWidget);
  });

  testWidgets('Skip button jumps directly from onboarding to home', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.onboarding),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Form Workspace'), findsOneWidget);
  });
}
