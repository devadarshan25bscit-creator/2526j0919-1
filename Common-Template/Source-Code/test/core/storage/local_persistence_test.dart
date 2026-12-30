import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/dashboard/data/guides_repository.dart';
import 'package:formly/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/document_checklist_controller.dart';
import 'package:formly/features/dashboard/presentation/controllers/guide_progress_controller.dart';
import 'package:formly/features/search/presentation/controllers/formly_search_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'Bookmarks, checklists, progress, recents, and searches persist locally',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await SharedPreferencesLocalStore.create();

      // Session 1: mutate all persisted stores
      final dashboard1 = DashboardController(
        repository: InMemoryGuidesRepository(),
        localStore: store,
      );
      dashboard1.toggleSaved('guide-scholarship');
      dashboard1.markGuideViewed('guide-visa');
      dashboard1.markGuideViewed('guide-lease');

      final checklist1 = DocumentChecklistController(localStore: store);
      checklist1.setStatus('guide-passport', 0, DocumentStatus.ready);
      checklist1.setStatus('guide-passport', 1, DocumentStatus.missing);
      checklist1.setStatus('guide-passport', 2, DocumentStatus.notApplicable);

      final progress1 = GuideProgressController(localStore: store);
      progress1.completeStepAndAdvance('guide-passport', 0, 5);
      progress1.completeStepAndAdvance('guide-passport', 1, 5);

      final search1 = FormlySearchController(localStore: store);
      search1.recordSearch('Birth certificate');

      // Allow fire-and-forget writes to settle
      await Future<void>.delayed(Duration.zero);

      dashboard1.dispose();
      checklist1.dispose();
      progress1.dispose();
      search1.dispose();

      // Session 2: recreate controllers from SharedPreferences
      final reloadedStore = await SharedPreferencesLocalStore.create();
      final dashboard2 = DashboardController(
        repository: InMemoryGuidesRepository(),
        localStore: reloadedStore,
      );
      final checklist2 = DocumentChecklistController(localStore: reloadedStore);
      final progress2 = GuideProgressController(localStore: reloadedStore);
      final search2 = FormlySearchController(localStore: reloadedStore);

      addTearDown(dashboard2.dispose);
      addTearDown(checklist2.dispose);
      addTearDown(progress2.dispose);
      addTearDown(search2.dispose);

      expect(dashboard2.isSaved('guide-scholarship'), isTrue);
      expect(dashboard2.allRecentlyViewedGuides.first.id, 'guide-lease');

      expect(
        checklist2.statusFor('guide-passport', 0),
        DocumentStatus.ready,
      );
      expect(
        checklist2.statusFor('guide-passport', 1),
        DocumentStatus.missing,
      );
      expect(
        checklist2.statusFor('guide-passport', 2),
        DocumentStatus.notApplicable,
      );

      expect(progress2.completedCount('guide-passport'), 2);
      expect(progress2.currentStepFor('guide-passport', 5), 2);

      expect(search2.recentSearches.first, 'Birth certificate');
    },
  );

  testWidgets('Saved hub switches across Bookmarks, Checklists, and Recent', (
    tester,
  ) async {
    final store = InMemoryLocalStore();
    await store.writeDocumentStatuses({
      'guide-passport': {0: 'ready', 1: 'missing'},
    });

    await tester.pumpWidget(
      FormlyApp(
        initialRoute: AppRouter.home,
        localStore: store,
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Saved')),
    );
    await tester.pumpAndSettle();

    expect(find.text('On device'), findsOneWidget);
    expect(find.text('Passport Application Guide'), findsWidgets);

    // Switch to Checklists tab
    await tester.tap(find.textContaining('Checklists ('));
    await tester.pumpAndSettle();
    expect(find.text('1 Ready'), findsOneWidget);
    expect(find.text('1 Missing'), findsOneWidget);

    // Switch to Recent tab
    await tester.tap(find.textContaining('Recent ('));
    await tester.pumpAndSettle();
    expect(find.text('Passport Application Guide'), findsWidgets);
  });
}
