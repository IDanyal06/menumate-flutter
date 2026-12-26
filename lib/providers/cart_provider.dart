import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

// CartProvider stores all items in the user's cart.
// ChangeNotifier tells the screen to refresh whenever the cart changes.
class CartProvider extends ChangeNotifier {
  // Key name used to save the cart on the phone.
  static const String _cartPrefKey = 'saved_cart_items';

  // Tax is 5% (0.05) and delivery fee is Rs. 150.
  static const double taxRate = 0.05;
  static const double standardDeliveryFee = 150.0;

  // Private list of items currently in the cart.
  final List<CartItem> _items = [];
  PlacedOrder? _lastOrder;

  // Public getters so screens can read cart data safely.
  List<CartItem> get items => List.unmodifiable(_items);
  PlacedOrder? get lastOrder => _lastOrder;

  // Total number of items (shown on the cart badge icon).
  int get totalQuantity =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;

  // Subtotal = sum of all item prices x quantity.
  double get subtotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  // Tax = 5% of subtotal.
  double get tax => subtotal * taxRate;

  // Delivery is Rs. 150. Pickup is Free (Rs. 0).
  double deliveryFeeFor(FulfillmentType type) {
    if (_items.isEmpty) return 0.0;
    return type == FulfillmentType.delivery ? standardDeliveryFee : 0.0;
  }

  // Final total = subtotal + tax + delivery fee.
  double totalFor(FulfillmentType type) =>
      subtotal + tax + deliveryFeeFor(type);

  // Save the cart on the phone so it stays after closing the app.
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> dataList = [];

    for (final cartItem in _items) {
      dataList.add({
        'itemId': cartItem.item.id,
        'sizeId': cartItem.selectedSize?.id,
        'addOnIds': cartItem.selectedAddOns.map((a) => a.id).toList(),
        'quantity': cartItem.quantity,
      });
    }

    await prefs.setString(_cartPrefKey, json.encode(dataList));
  }

  // Load the saved cart when the app starts (after menu items are loaded).
  Future<void> loadSavedCart(List<MenuItem> menuItems) async {
    if (menuItems.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final savedText = prefs.getString(_cartPrefKey);
    if (savedText == null || savedText.isEmpty) return;

    final List<dynamic> decoded = json.decode(savedText) as List<dynamic>;
    _items.clear();

    for (final entry in decoded) {
      final map = entry as Map<String, dynamic>;
      final itemId = map['itemId'] as String?;
      final sizeId = map['sizeId'] as String?;
      final addOnIds = (map['addOnIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      final quantity = (map['quantity'] as num?)?.toInt() ?? 1;

      // Find the matching menu item by ID.
      MenuItem? matchedItem;
      for (final m in menuItems) {
        if (m.id == itemId) {
          matchedItem = m;
          break;
        }
      }
      if (matchedItem == null) continue;

      // Find the matching size (if any).
      SizeOption? matchedSize;
      for (final s in matchedItem.sizes) {
        if (s.id == sizeId) {
          matchedSize = s;
          break;
        }
      }
      matchedSize ??=
          matchedItem.sizes.isNotEmpty ? matchedItem.sizes.first : null;

      // Find the matching add-ons.
      final matchedAddOns = matchedItem.addOns
          .where((a) => addOnIds.contains(a.id))
          .toList();

      final key = CartItem.buildKey(
        itemId: matchedItem.id,
        sizeId: matchedSize?.id,
        addOns: matchedAddOns,
      );

      _items.add(
        CartItem(
          key: key,
          item: matchedItem,
          selectedSize: matchedSize,
          selectedAddOns: matchedAddOns,
          quantity: quantity,
        ),
      );
    }

    notifyListeners(); // Refresh all screens showing the cart.
  }

  // Add an item to the cart (or add quantity if it is already there).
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
    notifyListeners();
    _saveCart();
  }

  // Change item quantity. If quantity becomes 0, remove the item.
  void updateQuantity(String key, int newQuantity) {
    final index = _items.indexWhere((c) => c.key == key);
    if (index < 0) return;

    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = newQuantity;
    }
    notifyListeners();
    _saveCart();
  }

  // Remove one item from the cart.
  void removeItem(String key) {
    _items.removeWhere((c) => c.key == key);
    notifyListeners();
    _saveCart();
  }

  // Remove all items from the cart.
  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }

  // Save a copy of the order and clear the cart.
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
    _saveCart();
    return order;
  }
}
