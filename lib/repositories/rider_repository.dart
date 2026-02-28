import 'dart:math';

import '../services/supabase_service.dart';
import '../models/rider.dart';

class RiderRepository {
  final SupabaseService _supabaseService = SupabaseService();

  Future<List<Rider>> getAvailableRiders({
    required double latitude,
    required double longitude,
    double radiusKm = 5,
    bool? serviceFoodDelivery,
    bool? serviceRideHailing,
  }) async {
    try {
      var query = _supabaseService
          .from('riders')
          .select()
          .eq('is_active', true)
          .eq('is_online', true)
          .eq('is_verified', true);

      if (serviceFoodDelivery != null) {
        query = query.eq('service_food_delivery', serviceFoodDelivery);
      }
      if (serviceRideHailing != null) {
        query = query.eq('service_ride_hailing', serviceRideHailing);
      }

      final response = await query;

      final riders = (response as List)
          .map((json) => Rider.fromJson(json))
          .toList();

      return riders.where((rider) {
        if (rider.currentLatitude == null || rider.currentLongitude == null) {
          return false;
        }
        final distance = _calculateDistance(
          latitude,
          longitude,
          rider.currentLatitude!,
          rider.currentLongitude!,
        );
        return distance <= radiusKm;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Rider?> getRiderById(String riderId) async {
    try {
      final response = await _supabaseService
          .from('riders')
          .select()
          .eq('id', riderId)
          .single();

      return Rider.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<Rider?> getNearestAvailableRider({
    required double latitude,
    required double longitude,
    bool? serviceFoodDelivery,
    bool? serviceRideHailing,
  }) async {
    try {
      final riders = await getAvailableRiders(
        latitude: latitude,
        longitude: longitude,
        radiusKm: 10,
        serviceFoodDelivery: serviceFoodDelivery,
        serviceRideHailing: serviceRideHailing,
      );

      if (riders.isEmpty) return null;

      riders.sort((a, b) {
        final distanceA = _calculateDistance(
          latitude,
          longitude,
          a.currentLatitude!,
          a.currentLongitude!,
        );
        final distanceB = _calculateDistance(
          latitude,
          longitude,
          b.currentLatitude!,
          b.currentLongitude!,
        );
        return distanceA.compareTo(distanceB);
      });

      return riders.first;
    } catch (e) {
      return null;
    }
  }

  Stream<Rider> subscribeToRiderLocation(String riderId) {
    return _supabaseService
        .client
        .from('riders')
        .stream(primaryKey: ['id'])
        .eq('id', riderId)
        .map((data) => Rider.fromJson(data.first));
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
}
