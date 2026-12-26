class MenuCategory {
  final String id;
  final String name;
  final String icon;

  const MenuCategory({
    required this.id,
    required this.name,
    required this.icon,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
    );
  }
}

class SizeOption {
  final String id;
  final String name;
  final double priceDelta;

  const SizeOption({
    required this.id,
    required this.name,
    required this.priceDelta,
  });

  factory SizeOption.fromJson(Map<String, dynamic> json) {
    return SizeOption(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDelta: (json['priceDelta'] as num).toDouble(),
    );
  }
}

class AddOnOption {
  final String id;
  final String name;
  final double price;

  const AddOnOption({
    required this.id,
    required this.name,
    required this.price,
  });

  factory AddOnOption.fromJson(Map<String, dynamic> json) {
    return AddOnOption(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }
}

class MenuItem {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final double price;
  final double rating;
  final int reviews;
  final int prepMinutes;
  final int calories;
  final bool isPopular;
  final String imageUrl;
  final String accentColor;
  final List<SizeOption> sizes;
  final List<AddOnOption> addOns;

  const MenuItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.prepMinutes,
    required this.calories,
    required this.isPopular,
    required this.imageUrl,
    required this.accentColor,
    required this.sizes,
    required this.addOns,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      reviews: json['reviews'] as int,
      prepMinutes: json['prepMinutes'] as int,
      calories: json['calories'] as int,
      isPopular: json['isPopular'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String,
      accentColor: json['accentColor'] as String? ?? 'E65100',
      sizes: (json['sizes'] as List<dynamic>? ?? [])
          .map((e) => SizeOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      addOns: (json['addOns'] as List<dynamic>? ?? [])
          .map((e) => AddOnOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
