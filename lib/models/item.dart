class Item {
  final int? id;                // nullable until created on server
  String name;
  String? description;
  Map<String, dynamic>? extra;  // room for unknown API fields

  Item({
    this.id,
    required this.name,
    this.description,
    this.extra,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: (json['id'] as num?)?.toInt(),
        name: (json['name'] ?? json['title'] ?? '').toString(),
        description: (json['description'] ?? json['body'])?.toString(),
        extra: Map<String, dynamic>.from(json)..removeWhere((k, _) => k == 'id' || k == 'name' || k == 'title' || k == 'description' || k == 'body'),
      );

  Map<String, dynamic> toJson() {
    final base = <String, dynamic>{
      if (id != null) 'id': id,
      // adapt these keys to your API when you wire it:
      'name': name,
      'description': description,
    };
    if (extra != null) base.addAll(extra!);
    return base;
  }

  Item copyWith({int? id, String? name, String? description, Map<String, dynamic>? extra}) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      extra: extra ?? this.extra,
    );
  }
}
