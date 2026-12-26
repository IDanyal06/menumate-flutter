import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

// ChangeNotifier lets screens automatically update when the cart changes.
class CartProvider extends ChangeNotifier {
  // Tax is 5% (0.05) and standard delivery fee is Rs. 150.
  static const double taxRate = 0.05;
  static const double standardDeliveryFee = 150.0;

  // Private list of items currently in the cart.
  final List<CartItem> _items = [];
  PlacedOrder? _lastOrder;

  // Public getters so screens can read cart data safely.
  List<CartItem> get items => List.unmodifiable(_items);
  PlacedOrder? get lastOrder => _lastOrder;

  // Count total quantity across all cart items (used for the cart badge).
  int get totalQuantity =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;

  // Subtotal = sum of (item unit price × quantity).
  double get subtotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  // Tax = 5% of subtotal.
  double get tax => subtotal * taxRate;

  // Delivery costs Rs. 150; Pickup is free (Rs. 0).
  double deliveryFeeFor(FulfillmentType type) {
    if (_items.isEmpty) return 0.0;
    return type == FulfillmentType.delivery ? standardDeliveryFee : 0.0;
  }

  // Final total shown to the user.
  double totalFor(FulfillmentType type) =>
      subtotal + tax + deliveryFeeFor(type);

  // Add a new item (or increase quantity if the exact same option exists).
  void addItem({
    required MenuItem item,
    SizeOption? selectedSize,
    List<AddOnOption> selectedAddOns = const [],
    int quantity = 1,
  }) {
    final effectiveSize =
        selectedSize ?? (item.sizes.isNotEmpty ? item.sizes.first : null);
    final key = CartItem.buildKey(
      itemId: item.id,
      sizeId: effectiveSize?.id,
      addOns: selectedAddOns,
    );

    final existingIndex = _items.indexWhere((c) => c.key == key);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(
        CartItem(
          key: key,
          item: item,
          selectedSize: effectiveSize,
          selectedAddOns: List<AddOnOption>.from(selectedAddOns),
          quantity: quantity,
        ),
      );
    }
    notifyListeners(); // Tells all listening widgets to rebuild.
  }

  // Update quantity; removes the item if quantity becomes 0.
  void updateQuantity(String key, int newQuantity) {
    final index = _items.indexWhere((c) => c.key == key);
    if (index < 0) return;

    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = newQuantity;
    }
    notifyListeners();
  }

  void removeItem(String key) {
    _items.removeWhere((c) => c.key == key);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // Save a snapshot of the order and empty the cart.
  PlacedOrder placeOrder({
    required String customerName,
    required String phone,
    required FulfillmentType fulfillmentType,
    String? address,
    String? notes,
  }) {
    final fee = deliveryFeeFor(fulfillmentType);
    final orderId =
        'MM-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final order = PlacedOrder(
      orderId: orderId,
      createdAt: DateTime.now(),
      customerName: customerName.trim(),
      phone: phone.trim(),
      fulfillmentType: fulfillmentType,
      address: fulfillmentType == FulfillmentType.delivery
          ? address?.trim()
          : null,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      items: List<CartItem>.from(_items),
      subtotal: subtotal,
      tax: tax,
      deliveryFee: fee,
      total: subtotal + tax + fee,
    );
    _lastOrder = order;
    _items.clear();
    notifyListeners();
    return order;
  }
}
