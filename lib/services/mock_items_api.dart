import 'dart:async';
import '../models/item.dart';
import 'items_api.dart';

class MockItemsApi implements ItemsApi {
  final List<Item> _items = [
    Item(id: 1, name: 'Keyboard', description: 'Mechanical, blue switches', price: 159.90, category: 'Peripherals'),
    Item(id: 2, name: 'Mouse', description: 'Wireless, silent click',      price: 89.50,  category: 'Peripherals'),
    Item(id: 3, name: 'Monitor 27"', description: 'QHD 165Hz',             price: 1199.0, category: 'Displays'),
    Item(id: 4, name: 'USB-C Hub', description: '8-in-1, PD 100W',         price: 199.0,  category: 'Accessories'),
  ];

  int _nextId = 100;
  Duration get _latency => const Duration(milliseconds: 350);

  @override
  Future<List<Item>> list({String? search}) async {
    await Future.delayed(_latency);
    if (search == null || search.trim().isEmpty) return List.unmodifiable(_items);
    final s = search.toLowerCase();
    return _items.where((it) =>
      it.name.toLowerCase().contains(s) ||
      (it.description ?? '').toLowerCase().contains(s) ||
      it.category.toLowerCase().contains(s)
    ).toList(growable: false);
  }

  @override
  Future<Item> getById(int id) async {
    await Future.delayed(_latency);
    final found = _items.where((e) => e.id == id);
    if (found.isEmpty) throw Exception('Not found');
    return found.first;
  }

  @override
  Future<Item> create(Item item) async {
    await Future.delayed(_latency);
    final created = item.copyWith(id: _nextId++);
    _items.insert(0, created);            // show on top
    return created;
  }

  @override
  Future<Item> update(Item item) async {
    await Future.delayed(_latency);
    if (item.id == null) throw Exception('update requires id');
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
