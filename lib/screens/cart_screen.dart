import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../widgets/food_image.dart';
import '../widgets/quantity_stepper.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart (${cart.totalQuantity})'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: cart.clearCart,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 72,
                      color: colorScheme.onSurfaceVariant.withAlpha(150),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add items from the menu to start ordering.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 200,
                      child: FilledButton(
                        onPressed: () => context.go('/home'),
                        child: const Text('Browse Menu'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    ...cart.items.map((cartItem) {
                      final optionParts = <String>[];
                      if (cartItem.selectedSize != null) {
                        optionParts.add(cartItem.selectedSize!.name);
                      }
                      for (final addOn in cartItem.selectedAddOns) {
                        optionParts.add('+ ${addOn.name}');
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FoodImage(
                                  imageUrl: cartItem.item.imageUrl,
                                  accentHex: cartItem.item.accentColor,
                                  width: 78,
                                  height: 78,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cartItem.item.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            tooltip: 'Remove',
                                            onPressed: () => cart
                                                .removeItem(cartItem.key),
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              size: 20,
                                              color: colorScheme.error,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (optionParts.isNotEmpty)
                                        Text(
                                          optionParts.join(' • '),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          QuantityStepper(
                                            compact: true,
                                            quantity: cartItem.quantity,
                                            onDecrement: () =>
                                                cart.updateQuantity(
                                              cartItem.key,
                                              cartItem.quantity - 1,
                                            ),
                                            onIncrement: () =>
                                                cart.updateQuantity(
                                              cartItem.key,
                                              cartItem.quantity + 1,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            'Rs. ${cartItem.totalPrice.toStringAsFixed(0)}',
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _PriceRow(
                              label: 'Subtotal',
                              value: 'Rs. ${cart.subtotal.toStringAsFixed(0)}',
                            ),
                            const SizedBox(height: 8),
                            _PriceRow(
                              label: 'Tax (5%)',
                              value: 'Rs. ${cart.tax.toStringAsFixed(0)}',
                            ),
                            const SizedBox(height: 8),
                            _PriceRow(
                              label: 'Delivery Fee (Free for pickup)',
                              value:
                                  'Rs. ${cart.deliveryFeeFor(FulfillmentType.delivery).toStringAsFixed(0)}',
                            ),
                            const Divider(height: 24),
                            _PriceRow(
                              label: 'Estimated Total',
                              value:
                                  'Rs. ${cart.totalFor(FulfillmentType.delivery).toStringAsFixed(0)}',
                              isBold: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: colorScheme.outlineVariant.withAlpha(120),
                    ),
                  ),
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: FilledButton(
                      onPressed: () => context.push('/checkout'),
                      child: Text(
                        'Proceed to Checkout • Rs. ${cart.totalFor(FulfillmentType.delivery).toStringAsFixed(0)}',
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isBold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );

    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: isBold
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }
}
