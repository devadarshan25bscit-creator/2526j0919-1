import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/search/presentation/controllers/formly_search_controller.dart';

void main() {
  group('FormlySearchController', () {
    test('searches by title, category, and keyword with ranking', () {
      final guides = InMemoryGuidesRepository().fetchAll();
      final controller = FormlySearchController(initialRecent: const []);
      addTearDown(controller.dispose);

      // Keyword match
      controller.setQuery('kyc');
      final kycResults = controller.searchGuides(guides);
      expect(kycResults, isNotEmpty);
      expect(kycResults.first.guide.id, 'guide-bank');
      expect(kycResults.first.matchedKeyword, 'kyc');

      // Category match
      controller.setQuery('Certificates');
      final certResults = controller.searchGuides(guides);
      expect(certResults.length, 2);

      // Dynamic suggestions
      controller.setQuery('pass');
      expect(controller.suggestionsFor(guides), contains('Passport'));
    });

    test('records, deduplicates, removes, and clears recent searches', () {
      final controller = FormlySearchController(initialRecent: const ['Tax']);
      addTearDown(controller.dispose);

      controller.recordSearch('Passport');
      controller.recordSearch('tax');
      expect(controller.recentSearches.first, 'tax');
      expect(controller.recentSearches.length, 2);

      controller.removeRecent('Passport');
      expect(controller.recentSearches, ['tax']);

      controller.clearRecent();
      expect(controller.recentSearches, isEmpty);
    });
  });

  testWidgets('Search screen supports suggestions, keywords, and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.search),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recent searches'), findsOneWidget);
    expect(find.text('Search suggestions'), findsOneWidget);

    // Tap a popular suggestion chip -> instant results.
    await tester.tap(find.widgetWithText(ActionChip, 'KYC'));
    await tester.pumpAndSettle();
    expect(find.text('Opening a Bank Account'), findsOneWidget);
    expect(find.text('Keyword: kyc'), findsOneWidget);

    // Type nonsense query -> useful empty state with recovery chips.
    await tester.enterText(find.byType(TextField), 'zzzznotfound');
    await tester.pumpAndSettle();
    expect(find.text('No results for "zzzznotfound"'), findsOneWidget);
    expect(find.text('Clear search'), findsOneWidget);

    // Recovery chip restores results immediately.
    await tester.tap(find.widgetWithText(ActionChip, 'Passport'));
    await tester.pumpAndSettle();
    expect(find.text('Passport Application Guide'), findsWidgets);
  });
}
