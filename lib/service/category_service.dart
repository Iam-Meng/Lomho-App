import '../model/category.dart';
import 'storage_service.dart';

class CategoryService {
  final StorageService _storage;

  CategoryService(this._storage);

  List<Category> getAll({RecordType? type}) => _storage
      .getAllCategories()
      .where((category) => type == null || category.type == type)
      .toList(growable: false);

  Category createCategory(String name, RecordType type) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('Category name is required');
    if (clean.length > 20) {
      throw ArgumentError('Category name cannot exceed 20 characters');
    }
    if (getAll(
      type: type,
    ).any((category) => category.name.toLowerCase() == clean.toLowerCase())) {
      throw StateError('Category already exists');
    }

    final category = Category(
      id: 'custom-${_storage.nextId()}',
      name: clean,
      type: type,
    );
    _storage.customCategories.add(category);
    _storage.save();
    return category;
  }

  void deleteAll() => _storage.deleteAllCategories();
}
