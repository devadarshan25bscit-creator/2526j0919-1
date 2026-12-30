import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/auth/data/auth_repository.dart';

void main() {
  FormlyApp buildApp({String initialRoute = AppRouter.auth}) {
    return FormlyApp(
      initialRoute: initialRoute,
      authRepository: InMemoryAuthRepository(simulatedDelay: Duration.zero),
    );
  }

  testWidgets('Login validates inputs, toggles visibility, and shows errors', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);

    // Submit empty form -> validation messages shown.
    await tester.scrollUntilVisible(
      find.text('Sign In').last,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    // Password visibility toggle switches obscureText.
    EditableText passwordEditable() => tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextFormField).at(1),
        matching: find.byType(EditableText),
      ),
    );
    expect(passwordEditable().obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(passwordEditable().obscureText, isFalse);

    // Wrong password displays accessible error banner.
    await tester.enterText(
      find.byType(TextFormField).at(0),
      InMemoryAuthRepository.demoEmail,
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'WrongPass1');
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Incorrect password. Please double-check and try again.'),
      findsOneWidget,
    );

    // Use demo credentials to sign in cleanly.
    await tester.tap(find.text('Use demo account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Alex'), findsOneWidget);
  });

  testWidgets('Registration switches smoothly, validates, and signs up user', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Jordan Lee');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'jordan@formly.app',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Formly99');
    await tester.enterText(find.byType(TextFormField).at(3), 'Different99');

    final submitBtn = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(3), 'Formly99');
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.textContaining('Jordan'), findsOneWidget);
  });

  testWidgets('Guest access screen opens and enters workspace as guest', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Continue as Guest'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Explore Formly freely'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Sam');
    await tester.ensureVisible(find.text('Enter Workspace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Workspace'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sam'), findsOneWidget);
    expect(find.text('Guest session'), findsOneWidget);
  });
}
