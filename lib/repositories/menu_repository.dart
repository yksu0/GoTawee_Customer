import '../services/supabase_service.dart';
import '../models/menu_item.dart';

/// A recommended menu item paired with its restaurant info
class RecommendedItem {
  final MenuItem menuItem;
  final String restaurantName;
  final double? restaurantRating;

  RecommendedItem({
    required this.menuItem,
    required this.restaurantName,
    this.restaurantRating,
  });
}

class MenuRepository {
  final SupabaseService _supabaseService = SupabaseService();

  Future<List<MenuCategory>> getRestaurantCategories(String restaurantId) async {
    try {
      final response = await _supabaseService
          .from('menu_categories')
          .select()
          .eq('restaurant_id', restaurantId)
          .eq('is_active', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((json) => MenuCategory.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MenuItem>> getRestaurantMenuItems(String restaurantId) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select()
          .eq('restaurant_id', restaurantId)
          .eq('is_available', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((json) => MenuItem.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MenuItem>> getMenuItemsByCategory(
    String restaurantId,
    String categoryId,
  ) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select()
          .eq('restaurant_id', restaurantId)
          .eq('category_id', categoryId)
          .eq('is_available', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((json) => MenuItem.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<MenuItem>> getFeaturedItems(String restaurantId) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select()
          .eq('restaurant_id', restaurantId)
          .eq('is_featured', true)
          .eq('is_available', true)
          .order('display_order', ascending: true);

      return (response as List)
          .map((json) => MenuItem.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<MenuItem?> getMenuItemById(String itemId) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select()
          .eq('id', itemId)
          .single();

      return MenuItem.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<MenuItem>> searchMenuItems(
    String restaurantId,
    String query,
  ) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select()
          .eq('restaurant_id', restaurantId)
          .ilike('name', '%$query%')
          .eq('is_available', true)
          .order('name', ascending: true);

      return (response as List)
          .map((json) => MenuItem.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<MenuItem> createMenuItem(MenuItem item) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .insert(item.toJson())
          .select()
          .single();

      return MenuItem.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateMenuItem(String itemId, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      await _supabaseService
          .from('menu_items')
          .update(updates)
          .eq('id', itemId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteMenuItem(String itemId) async {
    try {
      await _supabaseService
          .from('menu_items')
          .delete()
          .eq('id', itemId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleItemAvailability(String itemId, bool isAvailable) async {
    try {
      await _supabaseService
          .from('menu_items')
          .update({
            'is_available': isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', itemId);
    } catch (e) {
      rethrow;
    }
  }

  Future<MenuCategory> createCategory(MenuCategory category) async {
    try {
      final response = await _supabaseService
          .from('menu_categories')
          .insert(category.toJson())
          .select()
          .single();

      return MenuCategory.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateCategory(
    String categoryId,
    Map<String, dynamic> updates,
  ) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      await _supabaseService
          .from('menu_categories')
          .update(updates)
          .eq('id', categoryId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _supabaseService
          .from('menu_categories')
          .delete()
          .eq('id', categoryId);
    } catch (e) {
      rethrow;
    }
  }

  /// Search menu items across ALL restaurants (global search)
  Future<List<RecommendedItem>> globalSearchMenuItems(String query, {int limit = 20}) async {
    try {
      final response = await _supabaseService
          .from('menu_items')
          .select('*, restaurants!inner(restaurant_name, rating)')
          .ilike('name', '%$query%')
          .eq('is_available', true)
          .order('name', ascending: true)
          .limit(limit);

      return (response as List).map((json) {
        final restaurantData = json['restaurants'] as Map<String, dynamic>?;
        final menuItem = MenuItem.fromJson(json);
        return RecommendedItem(
          menuItem: menuItem,
          restaurantName: restaurantData?['restaurant_name'] ?? 'Unknown',
          restaurantRating: restaurantData?['rating'] != null
              ? (restaurantData!['rating'] as num).toDouble()
              : null,
        );
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Fetches featured/recommended menu items across ALL restaurants
  /// with restaurant name joined via a Supabase foreign-key select.
  /// Optionally filters by category name (case-insensitive partial match).
  Future<List<RecommendedItem>> getAllRecommendedItems({
    int limit = 8,
    String? categoryName,
  }) async {
    try {
      final selectClause = categoryName != null
          ? '*, restaurants!inner(restaurant_name, rating), menu_categories!inner(name)'
          : '*, restaurants!inner(restaurant_name, rating)';

      var query = _supabaseService
          .from('menu_items')
          .select(selectClause)
          .eq('is_featured', true)
          .eq('is_available', true);

      if (categoryName != null) {
        query = query.ilike('menu_categories.name', '%$categoryName%');
      }

      final response = await query
          .order('display_order', ascending: true)
          .limit(limit);

      return (response as List).map((json) {
        final restaurantData = json['restaurants'] as Map<String, dynamic>?;
        final menuItem = MenuItem.fromJson(json);
        return RecommendedItem(
          menuItem: menuItem,
          restaurantName: restaurantData?['restaurant_name'] ?? 'Unknown',
          restaurantRating: restaurantData?['rating'] != null
              ? (restaurantData!['rating'] as num).toDouble()
              : null,
        );
      }).toList();
    } catch (e) {
      rethrow;
    }
  }
}
