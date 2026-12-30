import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/profile/domain/profile_preferences.dart';
import 'package:formly/features/profile/presentation/controllers/profile_controller.dart';
import 'package:formly/features/profile/presentation/screens/profile_settings_screen.dart';

void main() {
  test('ProfileController persists editable details and language locally', () {
    final store = InMemoryLocalStore();
    final controller = ProfileController(localStore: store);

    controller.saveDetails(
      displayName: 'Asha Verma',
      email: 'asha@example.com',
      phone: '+1 555 0100',
      bio: 'Preparing passport and bank forms',
    );
    controller.setLanguage(AppLanguage.hindi);

    final restored = ProfileController(localStore: store);
    expect(restored.details.displayName, 'Asha Verma');
    expect(restored.details.email, 'asha@example.com');
    expect(restored.details.phone, '+1 555 0100');
    expect(restored.details.bio, 'Preparing passport and bank forms');
    expect(restored.language, AppLanguage.hindi);
  });

  testWidgets(
    'Profile management edits details, changes language, toggles theme and alerts',
    (tester) async {
      final store = InMemoryLocalStore();
      await tester.pumpWidget(
        FormlyApp(
          localStore: store,
          initialRoute: AppRouter.profileManagement,
        ),
      );
      await tester.pumpAndSettle();

      final scroll = find
          .descendant(
            of: find.byType(ProfileSettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first;

      expect(find.text('Profile Management'), findsOneWidget);
      expect(find.text('Personal details'), findsOneWidget);

      // Edit full name and email, then save.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Riya Nair');
      await tester.enterText(fields.at(1), 'riya@example.com');
      await tester.scrollUntilVisible(
        find.text('Save Changes'),
        180,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Profile details saved.'), findsOneWidget);

      // Change language preference.
      await tester.scrollUntilVisible(
        find.text('App language'),
        220,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('App language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hindi'));
      await tester.pumpAndSettle();

      expect(find.text('हिन्दी (Hindi)'), findsOneWidget);

      // Switch theme mode.
      await tester.scrollUntilVisible(
        find.text('Dark'),
        220,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      // Toggle notification preference.
      await tester.scrollUntilVisible(
        find.text('Deadline alerts'),
        220,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deadline alerts'));
      await tester.pumpAndSettle();

      final persisted = ProfileController(localStore: store);
      expect(persisted.details.displayName, 'Riya Nair');
      expect(persisted.language, AppLanguage.hindi);
    },
  );
}
