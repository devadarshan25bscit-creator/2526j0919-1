import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';

void main() {
  testWidgets(
    'Guide detail renders all 7 sections and supports interactive checklist',
    (tester) async {
      final passportGuide = InMemoryGuidesRepository().fetchAll().firstWhere(
        (guide) => guide.id == 'guide-passport',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpWidget(
        const FormlyApp(initialRoute: AppRouter.home),
      );
      await tester.pumpAndSettle();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRouter.guideDetail, arguments: passportGuide);
      await tester.pumpAndSettle();

      final listScrollable = find.byType(Scrollable).first;

      expect(find.text('Form purpose'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Eligibility'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Eligibility'), findsOneWidget);

      // Interactive required documents checklist updates counter
      await tester.scrollUntilVisible(
        find.text('Required documents'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('0/4 ready'), findsOneWidget);

      final firstDoc = find.text(passportGuide.checklist.first);
      await tester.ensureVisible(firstDoc);
      await tester.pumpAndSettle();
      await tester.tap(firstDoc);
      await tester.pumpAndSettle();
      expect(find.text('1/4 ready'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Fees'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Fees'), findsOneWidget);
      expect(find.text('Deadlines'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Official links'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Official links'), findsOneWidget);
      expect(find.text('https://travel.state.gov'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Application instructions'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Application instructions'), findsOneWidget);
    },
  );
}
