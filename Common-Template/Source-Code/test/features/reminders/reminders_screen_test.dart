import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/app/router/app_router.dart';
import 'package:formly/core/storage/formly_local_store.dart';
import 'package:formly/features/reminders/domain/reminder_models.dart';
import 'package:formly/features/reminders/presentation/controllers/reminders_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Reminders and notification preferences persist locally', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferencesLocalStore.create();

    final controller1 = RemindersController(localStore: store);
    final added = controller1.addReminder(
      title: 'Submit scholarship form',
      type: ReminderType.deadline,
      dueDate: DateTime(2027, 1, 15),
      note: 'Check transcripts first',
    );
    controller1.updatePreferences(
      controller1.preferences.copyWith(
        quietHoursEnabled: true,
        leadTime: ReminderLeadTime.threeDays,
      ),
    );
    controller1.toggleCompleted(added.id);

    await Future<void>.delayed(Duration.zero);
    controller1.dispose();

    final reloaded = RemindersController(
      localStore: await SharedPreferencesLocalStore.create(),
    );
    addTearDown(reloaded.dispose);

    expect(
      reloaded.reminders.any((item) => item.id == added.id && item.completed),
      isTrue,
    );
    expect(reloaded.preferences.quietHoursEnabled, isTrue);
    expect(reloaded.preferences.leadTime, ReminderLeadTime.threeDays);
  });

  testWidgets('Reminders screen manages preferences and adds a reminder', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FormlyApp(initialRoute: AppRouter.reminders),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notification preferences'), findsOneWidget);
    expect(find.text('Enable reminders'), findsOneWidget);
    expect(find.text('Deadline reminders'), findsOneWidget);
    expect(find.text('Incomplete checklist alerts'), findsOneWidget);
    expect(find.text('Saved application tasks'), findsOneWidget);

    await tester.tap(find.text('Add Reminder'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Renew voter card',
    );
    await tester.ensureVisible(find.text('Save Reminder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Reminder'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Renew voter card'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Renew voter card'), findsOneWidget);
  });
}
