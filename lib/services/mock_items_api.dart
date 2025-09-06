import 'dart:async';
import '../models/item.dart';
import 'items_api.dart';

class MockItemsApi implements ItemsApi {
  final List<Item> _items = List.generate(
    8,
    (i) => Item(id: i + 1, name: 'Object ${i + 1}', description: 'Sample description #${i + 1}'),
  );

  int _nextId = 100;

  Duration get _latency => const Duration(milliseconds: 350);

  @override
  Future<List<Item>> list({String? search}) async {
    await Future.delayed(_latency);
    if (search == null || search.isEmpty) return List.unmodifiable(_items);
    final s = search.toLowerCase();
    return _items.where((it) => it.name.toLowerCase().contains(s) || (it.description ?? '').toLowerCase().contains(s)).toList();
  }

  @override
  Future<Item> getById(int id) async {
    await Future.delayed(_latency);
    return _items.firstWhere((e) => e.id == id);
  }

  @override
  Future<Item> create(Item item) async {
    await Future.delayed(_latency);
    final created = item.copyWith(id: _nextId++);
    _items.insert(0, created);
    return created;
  }

  @override
  Future<Item> update(Item item) async {
    await Future.delayed(_latency);
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx == -1) throw Exception('Not found');
    _items[idx] = item;
    return item;
  }

  @override
  Future<void> delete(int id) async {
    await Future.delayed(_latency);
    _items.removeWhere((e) => e.id == id);
  }
}
