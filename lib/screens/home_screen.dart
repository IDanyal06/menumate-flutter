import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/menu_item.dart';
import '../providers/menu_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/menu_item_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(String iconName) {
    switch (iconName) {
      case 'rice_bowl':
        return Icons.rice_bowl_rounded;
      case 'local_fire_department':
        return Icons.local_fire_department_rounded;
      case 'lunch_dining':
        return Icons.lunch_dining_rounded;
      case 'local_cafe':
        return Icons.local_cafe_rounded;
      case 'icecream':
        return Icons.icecream_rounded;
      default:
        return Icons.restaurant_menu_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final menuProvider = context.watch<MenuProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 19,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'MenuMate',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Favourites',
            onPressed: () => context.push('/favourites'),
            icon: Badge(
              isLabelVisible: menuProvider.favouritesCount > 0,
              label: Text('${menuProvider.favouritesCount}'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
          ),
          IconButton(
            tooltip:
                themeProvider.isDarkMode ? 'Switch to light' : 'Switch to dark',
            onPressed: themeProvider.toggleTheme,
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          const CartBadgeButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(context, menuProvider),
    );
  }

  Widget _buildBody(BuildContext context, MenuProvider menuProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (menuProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (menuProvider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                menuProvider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: menuProvider.loadMenu,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final filteredItems = menuProvider.filteredItems;
    final showPopular = menuProvider.searchQuery.trim().isEmpty &&
        menuProvider.selectedCategoryId == 'all';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        final crossAxisCount = constraints.maxWidth >= 1020
            ? 3
            : (isWide ? 2 : 1);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What are you craving today?',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Order fresh food for delivery or pickup.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _searchController,
                          onChanged: menuProvider.setSearchQuery,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search food items...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: menuProvider.searchQuery.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      menuProvider.setSearchQuery('');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 60,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: menuProvider.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final MenuCategory cat = menuProvider.categories[index];
                        final selected =
                            cat.id == menuProvider.selectedCategoryId;
                        return ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: Icon(
                            _categoryIcon(cat.icon),
                            size: 18,
                            color: selected
                                ? colorScheme.onPrimary
                                : colorScheme.primary,
                          ),
                          label: Text(cat.name),
                          selectedColor: colorScheme.primary,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurface,
                          ),
                          onSelected: (_) => menuProvider.selectCategory(cat.id),
                        );
                      },
                    ),
                  ),
                ),
                if (showPopular) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Text(
                            'Popular Items',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 244,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: menuProvider.popularItems.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return PopularItemCard(
                            item: menuProvider.popularItems[index],
                          );
                        },
                      ),
                    ),
                  ),
                ],
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            showPopular
                                ? 'Full Menu'
                                : 'Results (${filteredItems.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!showPopular)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              menuProvider.clearFilters();
                            },
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                  ),
                ),
                if (filteredItems.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 54,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No matching dishes found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try a different keyword or switch category.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (crossAxisCount == 1)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverList.separated(
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return MenuItemListTile(item: filteredItems[index]);
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 124,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return MenuItemListTile(item: filteredItems[index]);
                        },
                        childCount: filteredItems.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
