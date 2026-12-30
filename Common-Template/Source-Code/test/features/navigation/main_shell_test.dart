import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/quiz/presentation/screens/quiz_screen.dart';

void main() {
  testWidgets(
    'Bottom navigation switches across all 5 tabs and preserves state',
    (tester) async {
      await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);
      expect(navBar, findsOneWidget);

      for (final label in ['Home', 'Explore', 'Saved', 'Quiz', 'Profile']) {
        expect(
          find.descendant(of: navBar, matching: find.text(label)),
          findsOneWidget,
        );
      }

      // Switch to Explore tab.
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Explore')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Explore Guides'), findsOneWidget);

      // Switch to Saved tab.
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Saved')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saved Guides'), findsOneWidget);
      expect(find.text('Passport Application Guide'), findsWidgets);

      // Switch to Quiz tab -> hub -> launch Forms quiz and answer Q1.
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Quiz')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Form Quizzes'), findsOneWidget);

      final formsCard = find.descendant(
        of: find.byType(QuizScreen),
        matching: find.text('Forms'),
      );
      await tester.ensureVisible(formsCard.first);
      await tester.pumpAndSettle();
      await tester.tap(formsCard.first);
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 4'), findsOneWidget);
      await tester.tap(find.text('The form is still being prepared'));
      await tester.pumpAndSettle();
      expect(find.text('Score: 1'), findsOneWidget);

      // Switch to Profile tab (Personal Dashboard).
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Profile')),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Dashboard'), findsOneWidget);
      expect(find.text('Learning progress'), findsOneWidget);

      // Return to Quiz tab and verify state was preserved.
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Quiz')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Score: 1'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Next Question'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(QuizScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Next Question'), findsOneWidget);
    },
  );
}
