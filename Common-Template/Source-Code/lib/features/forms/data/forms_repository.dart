import 'package:formly/features/forms/data/sample_forms.dart';
import 'package:formly/features/forms/domain/form_item.dart';

/// Contract for persisting and retrieving [FormItem] records.
///
/// Swap in a local database (Drift/SQLite) or REST/Firebase implementation
/// without modifying controllers or widgets.
abstract interface class FormsRepository {
  List<FormItem> fetchAll();
  void upsert(FormItem item);
  void deleteById(String id);
}

/// Default in-memory [FormsRepository] implementation backed by seed data.
class InMemoryFormsRepository implements FormsRepository {
  InMemoryFormsRepository({List<FormItem>? initialItems})
    : _items = List<FormItem>.of(initialItems ?? buildSampleForms());

  final List<FormItem> _items;

  @override
  List<FormItem> fetchAll() {
    final sorted = List<FormItem>.of(_items)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(sorted);
  }

  @override
  void upsert(FormItem item) {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index >= 0) {
      _items[index] = item;
    } else {
      _items.insert(0, item);
    }
  }

  @override
  void deleteById(String id) {
    _items.removeWhere((item) => item.id == id);
  }
}
