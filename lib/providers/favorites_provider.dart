import 'package:flutter/foundation.dart';

/// Favorites state management provider
/// Manages favorite items and restaurants across the app
class FavoritesProvider extends ChangeNotifier {
  final Set<String> _favoriteItems = {};
  final Set<String> _favoriteRestaurants = {};

  // Getters
  Set<String> get favoriteItems => Set.unmodifiable(_favoriteItems);
  Set<String> get favoriteRestaurants => Set.unmodifiable(_favoriteRestaurants);
  int get totalFavorites => _favoriteItems.length + _favoriteRestaurants.length;

  // Check if item is favorite
  bool isItemFavorite(String itemId) => _favoriteItems.contains(itemId);
  bool isRestaurantFavorite(String restaurantId) => _favoriteRestaurants.contains(restaurantId);

  // Toggle item favorite
  void toggleItemFavorite(String itemId) {
    if (_favoriteItems.contains(itemId)) {
      _favoriteItems.remove(itemId);
    } else {
      _favoriteItems.add(itemId);
    }
    notifyListeners();
  }

  // Toggle restaurant favorite
  void toggleRestaurantFavorite(String restaurantId) {
    if (_favoriteRestaurants.contains(restaurantId)) {
      _favoriteRestaurants.remove(restaurantId);
    } else {
      _favoriteRestaurants.add(restaurantId);
    }
    notifyListeners();
  }

  // Add item to favorites
  void addItemFavorite(String itemId) {
    _favoriteItems.add(itemId);
    notifyListeners();
  }

  // Remove item from favorites
  void removeItemFavorite(String itemId) {
    _favoriteItems.remove(itemId);
    notifyListeners();
  }

  // Add restaurant to favorites
  void addRestaurantFavorite(String restaurantId) {
    _favoriteRestaurants.add(restaurantId);
    notifyListeners();
  }

  // Remove restaurant from favorites
  void removeRestaurantFavorite(String restaurantId) {
    _favoriteRestaurants.remove(restaurantId);
    notifyListeners();
  }

  // Clear all favorites
  void clearAll() {
    _favoriteItems.clear();
    _favoriteRestaurants.clear();
    notifyListeners();
  }
}
