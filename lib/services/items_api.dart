import '../models/item.dart';

abstract class ItemsApi {
  Future<List<Item>> list({String? search});
  Future<Item> getById(int id);
  Future<Item> create(Item item);
  Future<Item> update(Item item); // expects item.id
  Future<void> delete(int id);
}
