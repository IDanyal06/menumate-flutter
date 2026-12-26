import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/menu_item.dart';

class MenuProvider extends ChangeNotifier {
  List<MenuCategory> _categories = [];
  List<MenuItem> _items = [];
  final Set<String> _favouriteIds = {};

  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  List<MenuCategory> get categories => _categories;
  List<MenuItem> get items => _items;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get favouritesCount => _favouriteIds.length;

  List<MenuItem> get popularItems =>
      _items.where((item) => item.isPopular).toList();

  List<MenuItem> get favouriteItems =>
      _items.where((item) => _favouriteIds.contains(item.id)).toList();

  List<MenuItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      final matchesCategory =
          _selectedCategoryId == 'all' || item.categoryId == _selectedCategoryId;
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.categoryId.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  MenuItem? findById(String id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  bool isFavourite(String id) => _favouriteIds.contains(id);

  void toggleFavourite(String id) {
    if (_favouriteIds.contains(id)) {
      _favouriteIds.remove(id);
    } else {
      _favouriteIds.add(id);
    }
    notifyListeners();
  }

  void selectCategory(String categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategoryId = 'all';
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> loadMenu() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawJson = await rootBundle.loadString('assets/data/menu.json');
      final decoded = json.decode(rawJson) as Map<String, dynamic>;

      _categories = (decoded['categories'] as List<dynamic>)
          .map((e) => MenuCategory.fromJson(e as Map<String, dynamic>))
          .toList();

      _items = (decoded['items'] as List<dynamic>)
          .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _errorMessage = 'Failed to load menu data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
