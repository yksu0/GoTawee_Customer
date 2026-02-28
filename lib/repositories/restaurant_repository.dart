import 'dart:math';

import '../services/supabase_service.dart';
import '../models/restaurant.dart';

class RestaurantRepository {
  final SupabaseService _supabaseService = SupabaseService();

  Future<List<Restaurant>> getAllRestaurants({
    bool? isActive,
    bool? isVerified,
  }) async {
    try {
      var query = _supabaseService.from('restaurants').select();

      if (isActive != null) {
        query = query.eq('is_active', isActive);
      }
      if (isVerified != null) {
        query = query.eq('is_verified', isVerified);
      }

      final response = await query.order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Restaurant?> getRestaurantById(String id) async {
    try {
      final response = await _supabaseService
          .from('restaurants')
          .select()
          .eq('id', id)
          .single();

      return Restaurant.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<Restaurant>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
  }) async {
    try {
      final response = await _supabaseService
          .from('restaurants')
          .select()
          .eq('is_active', true)
          .eq('is_verified', true);

      final restaurants = (response as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();

      return restaurants.where((restaurant) {
        if (restaurant.latitude == null || restaurant.longitude == null) {
          return false;
        }
        final distance = _calculateDistance(
          latitude,
          longitude,
          restaurant.latitude!,
          restaurant.longitude!,
        );
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Restaurant>> searchRestaurants(String query) async {
    try {
      final response = await _supabaseService
          .from('restaurants')
          .select()
          .or('restaurant_name.ilike.%$query%,business_name.ilike.%$query%')
          .eq('is_active', true)
          .eq('is_verified', true);

      return (response as List)
          .map((json) => Restaurant.fromJson(json))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * asin(sqrt(a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.141592653589793 / 180);
  }

  /// Returns the highest-rated active & verified restaurant (for Special Offer)
  Future<Restaurant?> getFeaturedRestaurant() async {
    try {
      final response = await _supabaseService
          .from('restaurants')
          .select()
          .eq('is_active', true)
          .eq('is_verified', true)
          .order('rating', ascending: false)
          .limit(1);

      final list = response as List;
      if (list.isEmpty) return null;
      return Restaurant.fromJson(list.first);
    } catch (e) {
      return null;
    }
  }
}
