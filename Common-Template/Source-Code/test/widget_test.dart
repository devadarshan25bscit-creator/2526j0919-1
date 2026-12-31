import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';

void main() {
  testWidgets('Formly home renders seeded forms and supports creating a form', (
    tester,
  ) async {
    await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.forms));

    expect(find.text('Formly'), findsOneWidget);
    expect(find.text('Customer Feedback'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Event Registration'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Event Registration'), findsOneWidget);

    await tester.tap(find.text('New Form'));
    await tester.pumpAndSettle();

    expect(find.text('Form details'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Workshop Signup',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Sign up form for the upcoming workshop.',
    );

    await tester.scrollUntilVisible(
      find.text('Create Form'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Create Form'), findsOneWidget);
    await tester.tap(find.text('Create Form'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();

    expect(find.text('Workshop Signup'), findsOneWidget);
  });

  testWidgets('Settings screen shows design system tokens and switches theme', (
    tester,
  ) async {
    await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Design System'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Design System'), findsOneWidget);
    expect(find.text('Indigo'), findsOneWidget);
    expect(find.text('Blue'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Brand Identity'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Brand Identity'), findsOneWidget);

    final darkThemeButton = find.descendant(
      of: find.byType(SegmentedButton<ThemeMode>),
      matching: find.text('Dark'),
    );
    await tester.scrollUntilVisible(
      darkThemeButton,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(darkThemeButton);
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
