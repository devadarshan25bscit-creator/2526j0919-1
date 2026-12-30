import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';

void main() {
  group('DocumentChecklistController', () {
    test('tracks Ready, Missing, N/A and excludes N/A from progress', () {
      final controller = DocumentChecklistController();
      addTearDown(controller.dispose);

      expect(controller.progressFor('g1', 4), 0);

      controller.setStatus('g1', 0, DocumentStatus.ready);
      controller.setStatus('g1', 1, DocumentStatus.missing);
      controller.setStatus('g1', 2, DocumentStatus.notApplicable);

      expect(controller.readyCount('g1'), 1);
      expect(controller.missingCount('g1'), 1);
      expect(controller.notApplicableCount('g1'), 1);
      expect(controller.applicableTotal('g1', 4), 3);
      expect(controller.progressFor('g1', 4), closeTo(1 / 3, 0.001));

      // Tapping active status toggles back to pending
      controller.setStatus('g1', 1, DocumentStatus.missing);
      expect(controller.missingCount('g1'), 0);
      expect(controller.statusFor('g1', 1), DocumentStatus.pending);

      controller.resetGuide('g1');
      expect(controller.hasAnySelection('g1'), isFalse);
    });
  });

  testWidgets(
    'Guide detail renders all 7 sections and tri-state document checklist',
    (tester) async {
      final passportGuide = InMemoryGuidesRepository().fetchAll().firstWhere(
        (guide) => guide.id == 'guide-passport',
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

      // Tri-state Required Documents Checklist
      await tester.scrollUntilVisible(
        find.text('Required documents'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('0 Ready'), findsOneWidget);
      expect(find.text('0 Missing'), findsOneWidget);
      expect(find.text('0 N/A'), findsOneWidget);

      final readyButtons = find.text('Ready');
      await tester.scrollUntilVisible(
        readyButtons.first,
        200,
        scrollable: listScrollable,
      );
      await tester.tap(readyButtons.first);
      await tester.pumpAndSettle();
      expect(find.text('1 Ready'), findsOneWidget);

      final missingButtons = find.text('Missing');
      await tester.scrollUntilVisible(
        missingButtons.at(1),
        200,
        scrollable: listScrollable,
      );
      await tester.tap(missingButtons.at(1));
      await tester.pumpAndSettle();
      expect(find.text('1 Missing'), findsOneWidget);

      final naButtons = find.text('N/A');
      await tester.scrollUntilVisible(
        naButtons.at(2),
        200,
        scrollable: listScrollable,
      );
      await tester.tap(naButtons.at(2));
      await tester.pumpAndSettle();
      expect(find.text('1 N/A'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Sample form explanations'),
        200,
        scrollable: listScrollable,
      );
      expect(find.text('Sample form explanations'), findsOneWidget);
      expect(find.text('Illustrative Example'), findsWidgets);
      expect(find.text('Surname / Given Names'), findsOneWidget);
      expect(
        find.text('Surname: SAMPLE  |  Given: JANE ALEX'),
        findsOneWidget,
      );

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
