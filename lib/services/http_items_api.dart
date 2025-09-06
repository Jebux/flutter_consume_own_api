import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';
import 'items_api.dart';

class HttpItemsApi implements ItemsApi {
  // TODO: Set your base URL and collection path.
  static const String baseUrl = 'https://YOUR_API_BASE_HERE';
  static const String itemsPath = '/items'; // change to your endpoint

  final http.Client _client;
  HttpItemsApi({http.Client? client}) : _client = client ?? http.Client();

  Uri _u([String path = '', Map<String, String>? q]) =>
      Uri.parse('$baseUrl$itemsPath$path').replace(queryParameters: q);

  @override
  Future<List<Item>> list({String? search}) async {
    final res = await _client.get(_u('', search == null ? null : {'q': search}));
    if (res.statusCode != 200) {
      throw Exception('GET failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as List;
    return data.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Item> getById(int id) async {
    final res = await _client.get(_u('/$id'));
    if (res.statusCode != 200) {
      throw Exception('GET /$id failed: ${res.statusCode}');
    }
    return Item.fromJson(jsonDecode(res.body));
  }

  @override
  Future<Item> create(Item item) async {
    final res = await _client.post(
      _u(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('POST failed: ${res.statusCode} ${res.body}');
    }
    return Item.fromJson(jsonDecode(res.body));
  }

  @override
  Future<Item> update(Item item) async {
    if (item.id == null) throw Exception('update() requires item.id');
    final res = await _client.put(
      _u('/${item.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 200) {
      throw Exception('PUT failed: ${res.statusCode} ${res.body}');
    }
    return Item.fromJson(jsonDecode(res.body));
  }

  @override
  Future<void> delete(int id) async {
    final res = await _client.delete(_u('/$id'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('DELETE failed: ${res.statusCode} ${res.body}');
    }
  }
}

