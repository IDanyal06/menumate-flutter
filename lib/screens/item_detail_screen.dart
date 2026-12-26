import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../providers/menu_provider.dart';
import '../widgets/food_image.dart';
import '../widgets/quantity_stepper.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  SizeOption? _selectedSize;
  final Set<String> _selectedAddOnIds = {};
  int _quantity = 1;
  bool _initialized = false;

  void _initDefaults(MenuItem item) {
    if (_initialized) return;
    _selectedSize = item.sizes.isNotEmpty ? item.sizes.first : null;
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final menuProvider = context.watch<MenuProvider>();
    final item = menuProvider.findById(widget.itemId);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Item')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Menu item not found.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Back to menu'),
              ),
            ],
          ),
        ),
      );
    }

    _initDefaults(item);
    final isFav = menuProvider.isFavourite(item.id);
    final selectedAddOns = item.addOns
        .where((a) => _selectedAddOnIds.contains(a.id))
        .toList();
    final unitPrice = item.price +
        (_selectedSize?.priceDelta ?? 0.0) +
        selectedAddOns.fold<double>(0.0, (sum, a) => sum + a.price);
    final totalPrice = unitPrice * _quantity;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.surface.withAlpha(220),
                ),
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton.filledTonal(
                  style: IconButton.styleFrom(
                    backgroundColor: colorScheme.surface.withAlpha(220),
                  ),
                  onPressed: () => menuProvider.toggleFavourite(item.id),
                  icon: Icon(
                    isFav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isFav ? Colors.redAccent : colorScheme.onSurface,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'item-image-${item.id}',
                child: FoodImage(
                  imageUrl: item.imageUrl,
                  accentHex: item.accentColor,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Rs. ${item.price.toStringAsFixed(0)}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _InfoPill(
                            icon: Icons.star_rounded,
                            iconColor: Colors.amber,
                            label: '${item.rating} (${item.reviews})',
                          ),
                          _InfoPill(
                            icon: Icons.schedule_rounded,
                            iconColor: colorScheme.primary,
                            label: '${item.prepMinutes} min',
                          ),
                          _InfoPill(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: Colors.deepOrange,
                            label: '${item.calories} kcal',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      if (item.sizes.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Choose Size',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: item.sizes.map((size) {
                            final selected = _selectedSize?.id == size.id;
                            final priceLabel = size.priceDelta > 0
                                ? ' (+Rs. ${size.priceDelta.toStringAsFixed(0)})'
                                : '';
                            return ChoiceChip(
                              selected: selected,
                              showCheckmark: false,
                              label: Text('${size.name}$priceLabel'),
                              selectedColor: colorScheme.primary,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurface,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedSize = size),
                            );
                          }).toList(),
                        ),
                      ],
                      if (item.addOns.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Optional Add-ons',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: item.addOns.asMap().entries.map((entry) {
                              final index = entry.key;
                              final addOn = entry.value;
                              final checked =
                                  _selectedAddOnIds.contains(addOn.id);
                              return Column(
                                children: [
                                  CheckboxListTile(
                                    value: checked,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    title: Text(
                                      addOn.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    secondary: Text(
                                      '+Rs. ${addOn.price.toStringAsFixed(0)}',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedAddOnIds.add(addOn.id);
                                        } else {
                                          _selectedAddOnIds.remove(addOn.id);
                                        }
                                      });
                                    },
                                  ),
                                  if (index < item.addOns.length - 1)
                                    const Divider(height: 1),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(color: colorScheme.outlineVariant.withAlpha(120)),
            ),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                children: [
                  QuantityStepper(
                    quantity: _quantity,
                    onDecrement: () {
                      if (_quantity > 1) {
                        setState(() => _quantity--);
                      }
                    },
                    onIncrement: () => setState(() => _quantity++),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        context.read<CartProvider>().addItem(
                              item: item,
                              selectedSize: _selectedSize,
                              selectedAddOns: selectedAddOns,
                              quantity: _quantity,
                            );
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                '${_quantity}x ${item.name} added to cart',
                              ),
                              action: SnackBarAction(
                                label: 'Cart',
                                onPressed: () => context.push('/cart'),
                              ),
                            ),
                          );
                        context.pop();
                      },
                      child: Text(
                        'Add • Rs. ${totalPrice.toStringAsFixed(0)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withAlpha(140),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
