import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/explore/presentation/screens/explore_guides_screen.dart';
import 'package:formly/features/explore/presentation/widgets/category_browse_card.dart';

void main() {
  testWidgets(
    'Explore shows popular, latest, recommended sections, categories, and sort',
    (tester) async {
      await tester.pumpWidget(const FormlyApp(initialRoute: AppRouter.home));
      await tester.pumpAndSettle();

      // Switch to Explore tab.
      final navBar = find.byType(NavigationBar);
      await tester.tap(
        find.descendant(of: navBar, matching: find.text('Explore')),
      );
      await tester.pumpAndSettle();

      final explore = find.byType(ExploreGuidesScreen);
      final scrollable = find
          .descendant(of: explore, matching: find.byType(Scrollable))
          .first;

      // Feed tabs exist.
      for (final tab in ['All', 'Popular', 'Latest', 'Recommended']) {
        expect(
          find.descendant(
            of: explore,
            matching: find.widgetWithText(ChoiceChip, tab),
          ),
          findsOneWidget,
        );
      }

      // All 6 category browse cards render.
      expect(
        find.descendant(of: explore, matching: find.byType(CategoryBrowseCard)),
        findsNWidgets(6),
      );

      // Curated sections appear in default All view.
      await tester.scrollUntilVisible(
        find.text('Popular guides'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Popular guides'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Recommended for you'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Recommended for you'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Latest guides'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Latest guides'), findsOneWidget);

      // Scroll back up and open sort sheet.
      await tester.drag(
        find.descendant(of: explore, matching: find.byType(CustomScrollView)),
        const Offset(0, 1200),
      );
      await tester.pumpAndSettle();

      final sortChip = find.descendant(
        of: explore,
        matching: find.widgetWithText(ActionChip, 'Most Popular'),
      );
      await tester.ensureVisible(sortChip);
      await tester.pumpAndSettle();
      await tester.tap(sortChip);
      await tester.pumpAndSettle();

      expect(find.text('Sort guides by'), findsOneWidget);
      await tester.tap(find.text('Quickest Read'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: explore,
          matching: find.widgetWithText(ActionChip, 'Quickest Read'),
        ),
        findsOneWidget,
      );

      // Filter by Certificates category card.
      final certificatesCard = find.ancestor(
        of: find.descendant(
          of: find.byType(CategoryBrowseCard),
          matching: find.text('Certificates'),
        ),
        matching: find.byType(CategoryBrowseCard),
      );
      await tester.ensureVisible(certificatesCard);
      await tester.pumpAndSettle();
      await tester.tap(certificatesCard);
      await tester.pumpAndSettle();

      expect(find.text('Showing Certificates guides'), findsOneWidget);
      expect(find.text('2 available • Quickest Read'), findsOneWidget);
    },
  );
}
