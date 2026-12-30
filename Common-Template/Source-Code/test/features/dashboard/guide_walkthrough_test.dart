import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';

void main() {
  group('GuideProgressController', () {
    test('tracks completion, advances to next step, and resets', () {
      final controller = GuideProgressController();
      addTearDown(controller.dispose);

      expect(controller.progressFor('g1', 3), 0);
      expect(controller.currentStepFor('g1', 3), 0);

      controller.completeStepAndAdvance('g1', 0, 3);
      expect(controller.completedCount('g1'), 1);
      expect(controller.currentStepFor('g1', 3), 1);
      expect(controller.isGuideCompleted('g1', 3), isFalse);

      controller.completeStepAndAdvance('g1', 1, 3);
      controller.completeStepAndAdvance('g1', 2, 3);
      expect(controller.isGuideCompleted('g1', 3), isTrue);
      expect(controller.progressFor('g1', 3), 1);

      controller.resetGuide('g1');
      expect(controller.completedCount('g1'), 0);
      expect(controller.currentStepFor('g1', 3), 0);
    });
  });

  testWidgets('Walkthrough steps through guide and celebrates completion', (
    tester,
  ) async {
    final passportGuide = InMemoryGuidesRepository().fetchAll().firstWhere(
      (guide) => guide.id == 'guide-passport',
    );

    await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(AppRouter.guideWalkthrough, arguments: passportGuide);
    await tester.pumpAndSettle();

    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Why this matters'), findsOneWidget);
    expect(find.text('Next action'), findsOneWidget);

    for (var i = 0; i < passportGuide.keySteps.length; i++) {
      final buttonLabel = i == passportGuide.keySteps.length - 1
          ? 'Complete Guide'
          : 'Mark Complete & Next';
      final button = find.text(buttonLabel);
      await tester.scrollUntilVisible(
        button,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('All steps completed!'), findsOneWidget);

    await tester.tap(find.text('Restart Steps'));
    await tester.pumpAndSettle();
    expect(find.text('0%'), findsOneWidget);
  });
}
