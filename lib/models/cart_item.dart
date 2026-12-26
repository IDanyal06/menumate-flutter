import 'menu_item.dart';

class CartItem {
  final String key;
  final MenuItem item;
  final SizeOption? selectedSize;
  final List<AddOnOption> selectedAddOns;
  int quantity;

  CartItem({
    required this.key,
    required this.item,
    this.selectedSize,
    this.selectedAddOns = const [],
    this.quantity = 1,
  });

  double get unitPrice {
    final sizeExtra = selectedSize?.priceDelta ?? 0.0;
    final addOnsExtra = selectedAddOns.fold<double>(
      0.0,
      (sum, addOn) => sum + addOn.price,
    );
    return item.price + sizeExtra + addOnsExtra;
  }

  double get totalPrice => unitPrice * quantity;

  static String buildKey({
    required String itemId,
    String? sizeId,
    required List<AddOnOption> addOns,
  }) {
    final sortedIds = addOns.map((a) => a.id).toList()..sort();
    return '$itemId|${sizeId ?? 'default'}|${sortedIds.join(',')}';
  }
}
