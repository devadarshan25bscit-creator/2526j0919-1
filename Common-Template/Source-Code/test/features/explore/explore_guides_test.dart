import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/features/explore/presentation/screens/explore_guides_screen.dart';
import 'package:formly/features/explore/presentation/widgets/category_browse_card.dart';

void main() {
  testWidgets(
    'Explore shows all 6 category cards and filters guides on tap',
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
      expect(
        find.descendant(of: explore, matching: find.byType(CategoryBrowseCard)),
        findsNWidgets(6),
      );

      for (final category in [
        'Government',
        'Education',
        'Employment',
        'Banking',
        'Certificates',
        'Personal Documents',
      ]) {
        expect(
          find.descendant(
            of: find.byType(CategoryBrowseCard),
            matching: find.text(category),
          ),
          findsOneWidget,
        );
      }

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
      expect(find.text('2 available'), findsOneWidget);
    },
  );
}
