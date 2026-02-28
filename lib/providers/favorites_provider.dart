import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';

/// Favorites state management provider
/// Persists favorites to Supabase `user_favorites` table
///
/// Expected Supabase table:
/// CREATE TABLE user_favorites (
///   id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
///   user_id UUID NOT NULL REFERENCES auth.users(id),
///   item_type TEXT NOT NULL CHECK (item_type IN ('menu_item', 'restaurant')),
///   item_id UUID NOT NULL,
///   created_at TIMESTAMPTZ DEFAULT now()
/// );
/// UNIQUE(user_id, item_type, item_id);
class FavoritesProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  final Set<String> _favoriteItems = {};
  final Set<String> _favoriteRestaurants = {};
  bool _isLoaded = false;

  // Getters
  Set<String> get favoriteItems => Set.unmodifiable(_favoriteItems);
  Set<String> get favoriteRestaurants => Set.unmodifiable(_favoriteRestaurants);
  int get totalFavorites => _favoriteItems.length + _favoriteRestaurants.length;
  bool get isLoaded => _isLoaded;

  // Check if item/restaurant is favorite
  bool isItemFavorite(String itemId) => _favoriteItems.contains(itemId);
  bool isRestaurantFavorite(String restaurantId) => _favoriteRestaurants.contains(restaurantId);

  /// Load all favorites from Supabase for the current user
  Future<void> loadFavorites() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      final response = await _supabaseService
          .from('user_favorites')
          .select('item_type, item_id')
          .eq('user_id', user.id);

      _favoriteItems.clear();
      _favoriteRestaurants.clear();

      for (final row in response as List) {
        final type = row['item_type'] as String;
        final itemId = row['item_id'] as String;
        if (type == 'menu_item') {
          _favoriteItems.add(itemId);
        } else if (type == 'restaurant') {
          _favoriteRestaurants.add(itemId);
        }
      }
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      // If the table doesn't exist yet, fail silently and use in-memory
      _isLoaded = true;
      debugPrint('FavoritesProvider.loadFavorites error: $e');
    }
  }

  // Toggle item favorite
  Future<void> toggleItemFavorite(String itemId) async {
    if (_favoriteItems.contains(itemId)) {
      _favoriteItems.remove(itemId);
      notifyListeners();
      await _removeFavorite('menu_item', itemId);
    } else {
      _favoriteItems.add(itemId);
      notifyListeners();
      await _addFavorite('menu_item', itemId);
    }
  }

  // Toggle restaurant favorite
  Future<void> toggleRestaurantFavorite(String restaurantId) async {
    if (_favoriteRestaurants.contains(restaurantId)) {
      _favoriteRestaurants.remove(restaurantId);
      notifyListeners();
      await _removeFavorite('restaurant', restaurantId);
    } else {
      _favoriteRestaurants.add(restaurantId);
      notifyListeners();
      await _addFavorite('restaurant', restaurantId);
    }
  }

  // Clear all favorites
  Future<void> clearAll() async {
    _favoriteItems.clear();
    _favoriteRestaurants.clear();
    notifyListeners();

    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;
      await _supabaseService
          .from('user_favorites')
          .delete()
          .eq('user_id', user.id);
    } catch (e) {
      debugPrint('FavoritesProvider.clearAll error: $e');
    }
  }

  /// Insert a favorite row into Supabase
  Future<void> _addFavorite(String type, String itemId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      await _supabaseService.from('user_favorites').upsert({
        'user_id': user.id,
        'item_type': type,
        'item_id': itemId,
      });
    } catch (e) {
      debugPrint('FavoritesProvider._addFavorite error: $e');
    }
  }

  /// Remove a favorite row from Supabase
  Future<void> _removeFavorite(String type, String itemId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      await _supabaseService
          .from('user_favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('item_type', type)
          .eq('item_id', itemId);
    } catch (e) {
      debugPrint('FavoritesProvider._removeFavorite error: $e');
    }
  }
}
