import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../models/item.dart';
import 'items_api.dart';

class HttpItemsApi implements ItemsApi {
  static const int _port = 7059;

  static String _host() {
    if (kIsWeb) return 'localhost';
    if (Platform.isAndroid) return '10.0.2.2'; // Android emulator → PC localhost
    return 'localhost';                        // Windows/macOS/Linux/iOS sim
  }

  // Use HTTP on Android (easier for local dev), HTTPS elsewhere
  static String _scheme() => Platform.isAndroid ? 'http' : 'https';

  Uri _uri(String path, {Map<String, String>? q}) => Uri(
        scheme: _scheme(),
        host: _host(),
        port: _port,
        path: path,
        queryParameters: q,
      );

  static IOClient _devIoClient() {
    final io = HttpClient()
      ..badCertificateCallback =
          (cert, host, port) => (host == 'localhost' || host == '10.0.2.2') && port == _port;
    return IOClient(io);
  }

  late final http.Client _client;
  HttpItemsApi({http.Client? client, bool allowSelfSignedDevCert = false}) {
    if (client != null) {
      _client = client;
    } else if (allowSelfSignedDevCert && !kIsWeb) {
      _client = _devIoClient();
    } else {
      _client = http.Client();
    }
  }

  Future<List<Item>> _getAll() async {
    final res = await _client.get(_uri('/Product/GetProducts'));
    if (res.statusCode != 200) {
      throw Exception('GET GetProducts failed: ${res.statusCode} ${res.body}');
    }
    final decoded = jsonDecode(res.body);
    final List data = decoded is List
        ? decoded
        : (decoded['data'] ?? decoded['result'] ?? decoded['items'] ?? const []);
    return data.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
  }

 @override
Future<List<Item>> list({String? search}) async {
  final s = (search ?? '').trim();

  // If empty, just list all
  if (s.isEmpty) {
    final resAll = await _client.get(_uri('/Product/GetProducts'));
    if (resAll.statusCode != 200) {
      throw Exception('GET GetProducts failed: ${resAll.statusCode} ${resAll.body}');
    }
    final decodedAll = jsonDecode(resAll.body);
    final List rawAll = decodedAll is List
        ? decodedAll
        : (decodedAll['data'] ?? decodedAll['result'] ?? decodedAll['items'] ?? const []);
    return rawAll.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Non-empty search → call your parameter endpoint first
  final res = await _client.get(
    _uri('/Product/GetProductsByParameter', q: {'parameter': s}),
  );

  // If the server accepts it:
  if (res.statusCode == 200) {
    final decoded = jsonDecode(res.body);
    final List raw = decoded is List
        ? decoded
        : (decoded['data'] ?? decoded['result'] ?? decoded['items'] ?? const []);
    final items = raw.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();

    // ✅ Always apply a local contains filter (case-insensitive)
    final q = s.toLowerCase();
    final filtered = items.where((it) {
      final name = it.name.toLowerCase();
      final desc = (it.description ?? '').toLowerCase();
      final cat  = it.category.toLowerCase();
      final priceStr = it.price.toString().toLowerCase();
      final idStr = (it.id ?? -1).toString();
      return name.contains(q) || desc.contains(q) || cat.contains(q) || priceStr.contains(q) || idStr == s;
    }).toList();

    return filtered;
  }

  // If server rejects (400/404), fall back to all → filter locally
  if (res.statusCode == 400 || res.statusCode == 404) {
    final all = await _client.get(_uri('/Product/GetProducts'));
    if (all.statusCode != 200) {
      throw Exception('GET GetProducts failed: ${all.statusCode} ${all.body}');
    }
    final decodedAll = jsonDecode(all.body);
    final List rawAll = decodedAll is List
        ? decodedAll
        : (decodedAll['data'] ?? decodedAll['result'] ?? decodedAll['items'] ?? const []);
    final items = rawAll.map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();

    final q = s.toLowerCase();
    return items.where((it) {
      final name = it.name.toLowerCase();
      final desc = (it.description ?? '').toLowerCase();
      final cat  = it.category.toLowerCase();
      final priceStr = it.price.toString().toLowerCase();
      final idStr = (it.id ?? -1).toString();
      return name.contains(q) || desc.contains(q) || cat.contains(q) || priceStr.contains(q) || idStr == s;
    }).toList();
  }

  throw Exception('GET GetProductsByParameter failed: ${res.statusCode} ${res.body}');
}


  @override
  Future<Item> getById(int id) async {
    final res = await _client.get(
      _uri('/Product/GetProductsByParameter', q: {'parameter': '$id'}),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final payload = decoded['data'] ?? decoded['result'] ?? decoded['item'] ?? decoded;
        if (payload is Map<String, dynamic>) return Item.fromJson(payload);
        if (payload is List && payload.isNotEmpty) {
          return Item.fromJson(payload.first as Map<String, dynamic>);
        }
      }
      if (decoded is List && decoded.isNotEmpty) {
        final m = decoded.cast<Map<String, dynamic>>().firstWhere(
          (e) => ((e['id'] ?? e['Id']) == id),
          orElse: () => decoded.first as Map<String, dynamic>,
        );
        return Item.fromJson(m);
      }
      throw Exception('Unexpected payload for id=$id: ${res.body}');
    }

    if (res.statusCode == 400 || res.statusCode == 404) {
      final all = await _getAll();
      final match = all.where((e) => e.id == id);
      if (match.isNotEmpty) return match.first;
    }

    throw Exception('GET by id failed: ${res.statusCode} ${res.body}');
  }

  @override
  Future<Item> create(Item item) async {
    final res = await _client.post(
      _uri('/Product/CreateProduct'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('POST CreateProduct failed: ${res.statusCode} ${res.body}');
    }
    if (res.body.isEmpty) return item;
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) {
      final payload = decoded['data'] ?? decoded['result'] ?? decoded;
      return Item.fromJson(payload as Map<String, dynamic>);
    }
    return item;
  }

  @override
  Future<Item> update(Item item) async {
    if (item.id == null) throw Exception('update() requires item.id');
    final res = await _client.post(
      _uri('/Product/UpdateProduct'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('POST UpdateProduct failed: ${res.statusCode} ${res.body}');
    }
    if (res.statusCode == 204 || res.body.isEmpty) return item;
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) {
      final payload = decoded['data'] ?? decoded['result'] ?? decoded;
      return Item.fromJson(payload as Map<String, dynamic>);
    }
    return item;
  }

@override
Future<void> delete(int id) async {
  final res = await _client.post(
    _uri('/Product/DeleteProduct'),
    headers: {
      'id': id.toString(),  
      'Accept': 'text/plain' 
    },
  );

  if (res.statusCode == 200 || res.statusCode == 204) return;

  final res2 = await _client.post(
    _uri('/Product/DeleteProduct'),
    headers: {'Id': id.toString(), 'Accept': 'text/plain'},
  );
  if (res2.statusCode == 200 || res2.statusCode == 204) return;

  throw Exception('POST DeleteProduct failed: ${res.statusCode} ${res.body}');
}
}
