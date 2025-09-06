class Item {
  final int? id;
  String name;
  String? description;
  double price;
  String category;

  Item({
    this.id,
    required this.name,
    this.description,
    required this.price,
    required this.category,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: (json['id'] as num?)?.toInt(),
        name: (json['name'] ?? '').toString(),
        description: (json['description'])?.toString(),
        price: (json['price'] as num).toDouble(),
        category: (json['category'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
      };

  Item copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
    );
  }
}
