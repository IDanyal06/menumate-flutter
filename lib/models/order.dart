import 'cart_item.dart';

enum FulfillmentType { delivery, pickup }

class PlacedOrder {
  final String orderId;
  final DateTime createdAt;
  final String customerName;
  final String phone;
  final FulfillmentType fulfillmentType;
  final String? address;
  final String? notes;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double total;

  const PlacedOrder({
    required this.orderId,
    required this.createdAt,
    required this.customerName,
    required this.phone,
    required this.fulfillmentType,
    this.address,
    this.notes,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.total,
  });
}
