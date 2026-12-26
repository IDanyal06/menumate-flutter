import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/menu_item_card.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final favourites = context.watch<MenuProvider>().favouriteItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: const [
          CartBadgeButton(),
          SizedBox(width: 4),
        ],
      ),
      body: favourites.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 68,
                      color: colorScheme.onSurfaceVariant.withAlpha(150),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No favourites yet',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the heart icon to save dishes here.',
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
                        child: const Text('Explore Menu'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: favourites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return MenuItemListTile(
                      item: favourites[index],
                      heroPrefix: 'item-image-fav',
                    );
                  },
                ),
              ),
            ),
    );
  }
}
