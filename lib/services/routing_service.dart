import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteInfo {
  final List<LatLng> polylinePoints;
  final double distanceKm;
  final int durationMinutes;
  final String distanceText;
  final String durationText;

  RouteInfo({
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMinutes,
    required this.distanceText,
    required this.durationText,
  });
}

class RoutingService {
  static final RoutingService _instance = RoutingService._internal();
  factory RoutingService() => _instance;
  RoutingService._internal();

  // OpenRouteService API - Free tier: 2000 requests/day
  // Get your free API key at: https://openrouteservice.org/dev/#/signup
  static const String _apiKey = 'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6ImNkNzMxOWJiNWYzZjRmZmQ5NTgwZjVjM2Y0MzljODgxIiwiaCI6Im11cm11cjY0In0=';
  static const String _baseUrl = 'https://api.openrouteservice.org/v2';

  /// Get route between two points
  Future<RouteInfo?> getRoute(LatLng start, LatLng end) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/directions/driving-car?api_key=$_apiKey&start=${start.longitude},${start.latitude}&end=${end.longitude},${end.latitude}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseRouteResponse(data);
      } else {
        // Fallback to estimated route if API fails
        return _estimateRoute(start, end);
      }
    } catch (e) {
      // Fallback to estimated route
      return _estimateRoute(start, end);
    }
  }

  RouteInfo? _parseRouteResponse(Map<String, dynamic> data) {
    try {
      final features = data['features'] as List;
      if (features.isEmpty) return null;

      final feature = features[0];
      final geometry = feature['geometry'];
      final properties = feature['properties'];
      final summary = properties['summary'];

      // Parse polyline coordinates
      final coordinates = geometry['coordinates'] as List;
      final polylinePoints = coordinates.map<LatLng>((coord) {
        return LatLng(coord[1].toDouble(), coord[0].toDouble());
      }).toList();

      // Parse distance and duration
      final distanceMeters = summary['distance'].toDouble();
      final durationSeconds = summary['duration'].toDouble();

      final distanceKm = distanceMeters / 1000;
      final durationMinutes = (durationSeconds / 60).ceil();

      return RouteInfo(
        polylinePoints: polylinePoints,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        distanceText: _formatDistance(distanceKm),
        durationText: _formatDuration(durationMinutes),
      );
    } catch (e) {
      return null;
    }
  }

  /// Estimate route when API is unavailable (straight line with factor)
  RouteInfo _estimateRoute(LatLng start, LatLng end) {
    const Distance distance = Distance();
    final straightLineKm = distance.as(LengthUnit.Kilometer, start, end);
    
    // Road distance is typically 1.3-1.5x straight line distance
    final estimatedKm = straightLineKm * 1.4;
    
    // Assume average speed of 30 km/h in city traffic
    final estimatedMinutes = ((estimatedKm / 30) * 60).ceil();

    // Generate simple polyline (straight line with midpoint)
    final midLat = (start.latitude + end.latitude) / 2;
    final midLng = (start.longitude + end.longitude) / 2;

    return RouteInfo(
      polylinePoints: [
        start,
        LatLng(midLat, midLng),
        end,
      ],
      distanceKm: estimatedKm,
      durationMinutes: estimatedMinutes,
      distanceText: _formatDistance(estimatedKm),
      durationText: _formatDuration(estimatedMinutes),
    );
  }

  String _formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).round()} m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) {
      return '$hours hr';
    }
    return '$hours hr $mins min';
  }

  /// Calculate fare based on distance and duration
  double calculateFare({
    required double distanceKm,
    required int durationMinutes,
    required String vehicleType,
  }) {
    // Base fares (Philippine Peso)
    double baseFare;
    double perKmRate;
    double perMinRate;

    switch (vehicleType) {
      case 'motorcycle':
        baseFare = 40;
        perKmRate = 10;
        perMinRate = 1;
        break;
      case 'car':
        baseFare = 50;
        perKmRate = 15;
        perMinRate = 2;
        break;
      case 'premium':
        baseFare = 80;
        perKmRate = 20;
        perMinRate = 3;
        break;
      default:
        baseFare = 40;
        perKmRate = 10;
        perMinRate = 1;
    }

    final distanceFare = distanceKm * perKmRate;
    final timeFare = durationMinutes * perMinRate;
    final totalFare = baseFare + distanceFare + timeFare;

    // Minimum fare
    final minFare = baseFare * 1.5;
    return totalFare < minFare ? minFare : totalFare;
  }
}
