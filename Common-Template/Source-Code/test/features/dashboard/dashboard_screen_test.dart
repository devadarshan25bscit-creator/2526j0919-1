import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';

void main() {
  testWidgets('Dashboard renders all sections and filters guides by search', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.home),
    );
    await tester.pumpAndSettle();

    // Greeting banner & search bar
    expect(find.textContaining('Good '), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);

    // Quick actions
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('My Forms'), findsOneWidget);
    expect(find.text('All Guides'), findsOneWidget);

    // Popular categories
    await tester.ensureVisible(find.text('Popular categories'));
    await tester.pumpAndSettle();
    expect(find.text('Tax & Finance'), findsWidgets);

    // Featured & recently viewed sections
    await tester.scrollUntilVisible(
      find.text('Featured guides'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Featured guides'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recently viewed guides'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recently viewed guides'), findsOneWidget);

    // Filter with search bar
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 800));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Passport');
    await tester.pumpAndSettle();

    expect(find.text('Passport Application Guide'), findsWidgets);
  });

  testWidgets('Opening a featured guide shows detail and updates recents', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.home),
    );
    await tester.pumpAndSettle();

    final featuredTitle = find.text('Scholarship & Aid Application').first;
    await tester.ensureVisible(featuredTitle);
    await tester.pumpAndSettle();
    await tester.tap(featuredTitle);
    await tester.pumpAndSettle();

    expect(find.text('What to keep ready'), findsOneWidget);
    expect(find.text('Key steps'), findsOneWidget);

    // Navigate back and verify it now appears under Recently viewed guides
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Recently viewed guides'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Scholarship & Aid Application'), findsWidgets);
  });
}
