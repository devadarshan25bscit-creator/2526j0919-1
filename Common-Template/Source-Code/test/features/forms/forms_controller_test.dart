import 'package:flutter_test/flutter_test.dart';
import 'package:formly/features/forms/data/forms_repository.dart';
import 'package:formly/features/forms/domain/form_item.dart';
import 'package:formly/features/forms/presentation/controllers/forms_controller.dart';

void main() {
  group('FormsController', () {
    late FormsController controller;

    setUp(() {
      final repo = InMemoryFormsRepository(
        initialItems: [
          FormItem(
            id: '1',
            title: 'Alpha Survey',
            description: 'Customer NPS',
            fieldCount: 4,
            responseCount: 10,
            status: FormStatus.active,
            updatedAt: DateTime(2026, 12),
          ),
          FormItem(
            id: '2',
            title: 'Beta Draft',
            description: 'Internal check-in',
            fieldCount: 3,
            responseCount: 0,
            status: FormStatus.draft,
            updatedAt: DateTime(2026, 11),
          ),
        ],
      );
      controller = FormsController(repository: repo);
    });

    tearDown(() => controller.dispose());

    test('computes aggregate metrics accurately', () {
      expect(controller.allItems.length, 2);
      expect(controller.activeCount, 1);
      expect(controller.totalResponses, 10);
    });

    test('filters by search query and status', () {
      controller.setSearchQuery('alpha');
      expect(controller.filteredItems.map((e) => e.id), ['1']);

      controller.setSearchQuery('');
      controller.setStatusFilter(FormStatus.draft);
      expect(controller.filteredItems.map((e) => e.id), ['2']);
    });

    test('creates, updates, and deletes forms', () {
      final created = controller.createForm(
        title: 'Launch Feedback',
        description: 'Collect launch comments',
        fieldCount: 7,
        status: FormStatus.active,
      );

      expect(controller.allItems.length, 3);
      expect(controller.activeCount, 2);

      controller.updateForm(created.copyWith(title: 'Updated Feedback'));
      expect(
        controller.allItems.firstWhere((e) => e.id == created.id).title,
        'Updated Feedback',
      );

      controller.deleteForm(created.id);
      expect(controller.allItems.length, 2);
    });
  });
}
