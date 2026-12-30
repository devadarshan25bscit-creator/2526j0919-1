import 'package:flutter/foundation.dart';
import 'package:formly/features/forms/data/forms_repository.dart';
import 'package:formly/features/forms/domain/form_item.dart';

/// Manages the forms list, search query, active status filter, and mutations.
class FormsController extends ChangeNotifier {
  FormsController({required FormsRepository repository})
    : _repository = repository,
      _items = repository.fetchAll();

  final FormsRepository _repository;
  List<FormItem> _items;
  String _searchQuery = '';
  FormStatus? _selectedStatus;

  List<FormItem> get allItems => _items;
  String get searchQuery => _searchQuery;
  FormStatus? get selectedStatus => _selectedStatus;

  int get activeCount =>
      _items.where((item) => item.status == FormStatus.active).length;

  int get totalResponses =>
      _items.fold(0, (sum, item) => sum + item.responseCount);

  List<FormItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      final matchesStatus =
          _selectedStatus == null || item.status == _selectedStatus;
      final matchesQuery =
          query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(FormStatus? status) {
    if (_selectedStatus == status) return;
    _selectedStatus = status;
    notifyListeners();
  }

  FormItem createForm({
    required String title,
    required String description,
    required int fieldCount,
    FormStatus status = FormStatus.draft,
  }) {
    final now = DateTime.now();
    final item = FormItem(
      id: 'form-${now.microsecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      fieldCount: fieldCount,
      responseCount: 0,
      status: status,
      updatedAt: now,
    );
    _repository.upsert(item);
    _reload();
    return item;
  }

  void updateForm(FormItem updated) {
    _repository.upsert(updated.copyWith(updatedAt: DateTime.now()));
    _reload();
  }

  void deleteForm(String id) {
    _repository.deleteById(id);
    _reload();
  }

  void _reload() {
    _items = _repository.fetchAll();
    notifyListeners();
  }
}
