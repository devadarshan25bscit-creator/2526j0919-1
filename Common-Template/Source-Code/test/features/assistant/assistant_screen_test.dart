import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/assistant/data/formly_assistant_engine.dart';
import 'package:formly/features/assistant/domain/assistant_models.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';

void main() {
  group('FormlyAssistantEngine', () {
    final guides = InMemoryGuidesRepository().fetchAll();
    final engine = FormlyAssistantEngine(guides);

    test('answers documents, eligibility, fees, and follow-up context', () {
      final docReply = engine.respond(
        'What documents do I need for a passport?',
      );
      expect(docReply.isVerified, isTrue);
      expect(docReply.intent, AssistantIntent.documents);
      expect(docReply.sourceGuides.first.id, 'guide-passport');
      expect(docReply.text, contains('Proof of citizenship'));

      // Follow-up stays anchored to the passport context guide.
      final feeReply = engine.respond(
        'What about the fees and deadlines?',
        contextGuide: docReply.focusGuide,
      );
      expect(feeReply.isVerified, isTrue);
      expect(feeReply.sourceGuides.first.id, 'guide-passport');
      expect(feeReply.text, contains('8–12 weeks'));

      // Category browse returns matching guides.
      final catReply = engine.respond('Show government guides');
      expect(catReply.intent, AssistantIntent.categoryBrowse);
      expect(catReply.sourceGuides, isNotEmpty);

      // Unknown query falls back honestly instead of guessing.
      final fallback = engine.respond('How do I register a spaceship on Mars?');
      expect(fallback.intent, AssistantIntent.fallback);
      expect(fallback.isVerified, isFalse);
      expect(fallback.text, contains("don't guess"));
    });
  });

  testWidgets(
    'Assistant screen responds to suggested and typed questions with verified cards',
    (tester) async {
      await tester.pumpWidget(
        const FormlyApp(initialRoute: AppRouter.assistant),
      );
      await tester.pumpAndSettle();

      expect(find.text('Formly Assistant'), findsOneWidget);
      expect(
        find.text('Answers grounded in verified Formly guides'),
        findsOneWidget,
      );
      expect(find.text('Passport documents'), findsOneWidget);

      // Tap a suggested question chip.
      await tester.tap(find.text('Passport documents'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Required documents for Passport'), findsOneWidget);
      expect(find.text('Passport Application Guide'), findsWidgets);
      expect(find.text('Context: Passport Application Guide'), findsOneWidget);

      // Type a follow-up question that relies on the active guide context.
      await tester.enterText(find.byType(TextField), 'Who is eligible?');
      await tester.tap(find.byTooltip('Send question'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Eligibility for Passport Application Guide'),
        findsOneWidget,
      );
      expect(find.textContaining('Minors require consent'), findsOneWidget);
    },
  );
}
