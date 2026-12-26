import 'package:flutter_test/flutter_test.dart';
import 'package:menumate/models/menu_item.dart';
import 'package:menumate/models/order.dart';
import 'package:menumate/providers/cart_provider.dart';

void main() {
  const sampleItem = MenuItem(
    id: 'bi1',
    name: 'Karachi Chicken Biryani',
    categoryId: 'biryani',
    description: 'Spicy basmati rice with chicken',
    price: 500,
    rating: 4.9,
    reviews: 100,
    prepMinutes: 15,
    calories: 650,
    isPopular: true,
    imageUrl: '',
    accentColor: 'E65100',
    sizes: [
      SizeOption(id: 'single', name: 'Single Plate', priceDelta: 0),
      SizeOption(id: 'full', name: 'Full Plate', priceDelta: 250),
    ],
    addOns: [
      AddOnOption(id: 'raita', name: 'Zeera Raita', price: 50),
    ],
  );

  group('CartProvider (PKR)', () {
    test('calculates subtotal, 5% tax, and delivery/pickup totals', () {
      final cart = CartProvider();
      cart.addItem(
        item: sampleItem,
        selectedSize: sampleItem.sizes[1], // +250
        selectedAddOns: [sampleItem.addOns.first], // +50
        quantity: 2,
      );

      // (500 + 250 + 50) * 2 = 1600
      expect(cart.totalQuantity, 2);
      expect(cart.subtotal, 1600);
      expect(cart.tax, 80); // 5% of 1600
      expect(cart.totalFor(FulfillmentType.delivery), 1600 + 80 + 150);
      expect(cart.totalFor(FulfillmentType.pickup), 1600 + 80);
    });

    test('updates quantity and removes item when quantity drops to 0', () {
      final cart = CartProvider();
      cart.addItem(item: sampleItem, quantity: 1);
      final key = cart.items.first.key;

      cart.updateQuantity(key, 3);
      expect(cart.totalQuantity, 3);
      expect(cart.subtotal, 1500);

      cart.updateQuantity(key, 0);
      expect(cart.isEmpty, isTrue);
      expect(cart.subtotal, 0);
    });

    test('placeOrder saves order and clears cart', () {
      final cart = CartProvider();
      cart.addItem(item: sampleItem, quantity: 1);

      final order = cart.placeOrder(
        customerName: 'Danyal Khan',
        phone: '0300-1234567',
        fulfillmentType: FulfillmentType.delivery,
        address: 'House 12, Street 4, Gulberg, Lahore',
      );

      expect(cart.isEmpty, isTrue);
      expect(cart.lastOrder?.orderId, order.orderId);
      expect(order.customerName, 'Danyal Khan');
      expect(order.deliveryFee, 150);
    });
  });
}
