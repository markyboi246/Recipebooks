class GroceryItem {
  final String id;
  final String name;
  final String quantity;
  final GroceryCategory category;
  bool isChecked;

  GroceryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
    this.isChecked = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'category': category.toString(),
      'isChecked': isChecked ? 1 : 0,
    };
  }

  factory GroceryItem.fromMap(Map<String, dynamic> map) {
    return GroceryItem(
      id: map['id'],
      name: map['name'],
      quantity: map['quantity'],
      category: GroceryCategory.values.firstWhere(
        (e) => e.toString() == map['category'],
      ),
      isChecked: map['isChecked'] == 1,
    );
  }

  GroceryItem copyWith({
    String? id,
    String? name,
    String? quantity,
    GroceryCategory? category,
    bool? isChecked,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}

enum GroceryCategory {
  proteins,
  produce,
  grains,
  dairy,
  pantry,
  other,
}

extension GroceryCategoryExtension on GroceryCategory {
  String get displayName {
    switch (this) {
      case GroceryCategory.proteins:
        return 'Proteins';
      case GroceryCategory.produce:
        return 'Produce';
      case GroceryCategory.grains:
        return 'Grains';
      case GroceryCategory.dairy:
        return 'Dairy';
      case GroceryCategory.pantry:
        return 'Pantry';
      case GroceryCategory.other:
        return 'Other';
    }
  }
}
