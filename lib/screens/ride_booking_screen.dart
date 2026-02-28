import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_colors.dart';
import '../services/location_service.dart';
import '../services/routing_service.dart';

class RideBookingScreen extends StatefulWidget {
  const RideBookingScreen({super.key});

  @override
  State<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends State<RideBookingScreen> {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  final RoutingService _routingService = RoutingService();
  final TextEditingController _destinationSearchController = TextEditingController();

  // Map state
  LatLng? _currentLocation;
  LatLng? _pickupLocation;
  LatLng? _destinationLocation;
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = false;

  // Trip info
  String? _estimatedFare;
  String? _estimatedDistance;
  String? _estimatedDuration;
  double _fareAmount = 0;

  bool _isSearchingDestination = false;
  List<Map<String, dynamic>> _destinationSearchResults = [];

  // Vehicle selection
  int _selectedVehicleIndex = 0;
  final List<Map<String, dynamic>> _vehicles = [
    {'name': 'Habal', 'icon': Icons.two_wheeler, 'type': 'motorcycle', 'desc': '1 passenger'},
    {'name': 'Tricycle', 'icon': Icons.electric_rickshaw, 'type': 'car', 'desc': '3 passengers'},
    {'name': 'Van', 'icon': Icons.airport_shuttle, 'type': 'premium', 'desc': '6 passengers'},
  ];

  // Bongao, Tawi-Tawi default location
  static const LatLng _defaultLocation = LatLng(5.0292, 119.7731);

  // Popular destinations for quick selection
  final List<Map<String, dynamic>> _popularDestinations = [
    {'icon': Icons.local_hospital, 'name': 'Hospital', 'address': 'Tawi-Tawi Provincial Hospital', 'lat': 5.0285, 'lng': 119.7710},
    {'icon': Icons.account_balance, 'name': 'Capitol', 'address': 'Provincial Capitol', 'lat': 5.0275, 'lng': 119.7695},
    {'icon': Icons.store, 'name': 'Market', 'address': 'Bongao Public Market', 'lat': 5.0298, 'lng': 119.7742},
    {'icon': Icons.school, 'name': 'School', 'address': 'MSU-TCTO', 'lat': 5.0320, 'lng': 119.7760},
    {'icon': Icons.local_airport, 'name': 'Airport', 'address': 'Sanga-Sanga Airport', 'lat': 5.0469, 'lng': 119.7428},
    {'icon': Icons.directions_boat, 'name': 'Port', 'address': 'Bongao Port', 'lat': 5.0265, 'lng': 119.7755},
  ];

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _destinationSearchController.dispose();
    super.dispose();
  }

  Future<void> _searchDestination(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _destinationSearchResults = [];
      });
      return;
    }

    setState(() => _isSearchingDestination = true);

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': trimmed,
        'format': 'json',
        'limit': '8',
        'addressdetails': '1',
      });

      final response = await http.get(
        uri,
        headers: const {
          'User-Agent': 'com.gotawi.app',
          'Accept': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is List) {
          setState(() {
            _destinationSearchResults = decoded
                .whereType<Map<String, dynamic>>()
                .map((e) => {
                      'display_name': e['display_name'],
                      'lat': e['lat'],
                      'lon': e['lon'],
                    })
                .toList();
          });
        }
      } else {
        setState(() {
          _destinationSearchResults = [];
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _destinationSearchResults = [];
      });
    } finally {
      if (mounted) setState(() => _isSearchingDestination = false);
    }
  }

  Future<void> _initLocation() async {
    final position = await _locationService.getCurrentPosition();
    
    if (position != null) {
      _currentLocation = LatLng(position.latitude, position.longitude);
    } else {
      _currentLocation = _defaultLocation;
    }

    _pickupLocation = _currentLocation;
    setState(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_currentLocation != null) {
        _mapController.move(_currentLocation!, 15);
      }
    });
  }

  Future<void> _calculateRoute() async {
    if (_pickupLocation == null || _destinationLocation == null) return;

    setState(() => _isLoadingRoute = true);

    final routeInfo = await _routingService.getRoute(_pickupLocation!, _destinationLocation!);

    if (routeInfo != null) {
      final vehicleType = _vehicles[_selectedVehicleIndex]['type'] as String;
      _fareAmount = _routingService.calculateFare(
        distanceKm: routeInfo.distanceKm,
        durationMinutes: routeInfo.durationMinutes,
        vehicleType: vehicleType,
      );

      setState(() {
        _routePoints = routeInfo.polylinePoints;
        _estimatedDistance = routeInfo.distanceText;
        _estimatedDuration = routeInfo.durationText;
        _estimatedFare = '₱${_fareAmount.toStringAsFixed(0)}';
        _isLoadingRoute = false;
      });

      _fitMapToRoute();
    } else {
      setState(() => _isLoadingRoute = false);
    }
  }

  void _fitMapToRoute() {
    if (_routePoints.isEmpty) return;

    double minLat = _routePoints.first.latitude;
    double maxLat = _routePoints.first.latitude;
    double minLng = _routePoints.first.longitude;
    double maxLng = _routePoints.first.longitude;

    for (final point in _routePoints) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(
      LatLng(minLat, minLng),
      LatLng(maxLat, maxLng),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(80),
      ),
    );
  }

  void _selectDestination(Map<String, dynamic> destination) {
    final lat = destination['lat'] as double;
    final lng = destination['lng'] as double;

    setState(() {
      _destinationLocation = LatLng(lat, lng);
    });

    _calculateRoute();
  }

  void _onMapTap(TapPosition tapPosition, LatLng position) {
    setState(() {
      _destinationLocation = position;
    });
    _calculateRoute();
  }

  void _onVehicleSelected(int index) {
    setState(() => _selectedVehicleIndex = index);
    if (_destinationLocation != null) {
      _calculateRoute();
    }
  }

  void _bookRide() {
    if (_destinationLocation == null) return;
    
    Navigator.pushNamed(
      context,
      '/ride-tracking',
      arguments: {
        'pickup': _pickupLocation,
        'destination': _destinationLocation,
        'fare': _fareAmount,
        'distance': _estimatedDistance,
        'duration': _estimatedDuration,
        'vehicleType': _vehicles[_selectedVehicleIndex]['type'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasDestination = _destinationLocation != null;
    
    return Scaffold(
      body: Stack(
        children: [
          // Full screen OpenStreetMap
          _buildMap(),
          
          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: _buildBackButton(),
          ),
          
          // Recenter button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: _buildRecenterButton(),
          ),
          
          // Center pin when no destination
          if (!hasDestination)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.evergreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Tap to set destination',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.location_on,
                    size: 48,
                    color: AppColors.amberFlame,
                  ),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.evergreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          
          // Bottom panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: hasDestination ? _buildBookingPanel() : _buildDestinationPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation ?? _defaultLocation,
        initialZoom: 15,
        onTap: _onMapTap,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.gotawi.app',
        ),
        if (_routePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routePoints,
                strokeWidth: 5,
                color: AppColors.turfGreen,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (_pickupLocation != null)
              Marker(
                point: _pickupLocation!,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            if (_destinationLocation != null)
              Marker(
                point: _destinationLocation!,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_on,
                  size: 40,
                  color: AppColors.amberFlame,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
            ),
          ],
        ),
        child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
      ),
    );
  }

  Widget _buildRecenterButton() {
    return GestureDetector(
      onTap: () {
        if (_currentLocation != null) {
          _mapController.move(_currentLocation!, 15);
        }
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
            ),
          ],
        ),
        child: const Icon(Icons.my_location, color: AppColors.turfGreen),
      ),
    );
  }

  Widget _buildDestinationPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.location_searching, color: AppColors.turfGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where are you going?',
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.evergreen,
                        ),
                      ),
                      Text(
                        'Tap on map or select below',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _destinationSearchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _searchDestination,
              decoration: InputDecoration(
                hintText: 'Search destination',
                hintStyle: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
                prefixIcon: const Icon(Icons.search, color: AppColors.evergreen),
                suffixIcon: _isSearchingDestination
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_destinationSearchController.text.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                _destinationSearchController.clear();
                                setState(() => _destinationSearchResults = []);
                              },
                              icon: const Icon(Icons.close),
                            ),
                          IconButton(
                            onPressed: () => _searchDestination(_destinationSearchController.text),
                            icon: const Icon(Icons.arrow_forward, color: AppColors.turfGreen),
                          ),
                        ],
                      ),
                filled: true,
                fillColor: AppColors.porcelain,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (_destinationSearchResults.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _destinationSearchResults.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _destinationSearchResults[index];
                    final title = (item['display_name'] ?? '').toString();
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.turfGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.place, color: AppColors.turfGreen),
                      ),
                      title: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.evergreen,
                        ),
                      ),
                      onTap: () {
                        final lat = double.tryParse((item['lat'] ?? '').toString());
                        final lon = double.tryParse((item['lon'] ?? '').toString());
                        if (lat == null || lon == null) return;

                        setState(() {
                          _destinationLocation = LatLng(lat, lon);
                          _destinationSearchResults = [];
                        });
                        _calculateRoute();
                        _mapController.move(_destinationLocation!, 15);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          // Popular destinations grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _popularDestinations.length,
              itemBuilder: (context, index) {
                final dest = _popularDestinations[index];
                return GestureDetector(
                  onTap: () => _selectDestination(dest),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.porcelain,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          dest['icon'] as IconData,
                          size: 28,
                          color: AppColors.turfGreen,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dest['name'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.evergreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 16 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildBookingPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // Trip summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.turfGreen.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // Route indicator
                  Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.turfGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 20,
                        color: AppColors.turfGreen.withValues(alpha: 0.3),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.amberFlame,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Locations
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Location',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.evergreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Selected Destination',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.evergreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Trip info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _estimatedDistance ?? '--',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.turfGreen,
                        ),
                      ),
                      Text(
                        _estimatedDuration ?? '--',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Vehicle selection
          SizedBox(
            height: 90,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _vehicles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final vehicle = _vehicles[index];
                final isSelected = _selectedVehicleIndex == index;
                return GestureDetector(
                  onTap: () => _onVehicleSelected(index),
                  child: Container(
                    width: 100,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.turfGreen : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.turfGreen : Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          vehicle['icon'] as IconData,
                          size: 28,
                          color: isSelected ? Colors.white : AppColors.evergreen,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vehicle['name'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : AppColors.evergreen,
                          ),
                        ),
                        Text(
                          vehicle['desc'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: 9,
                            color: isSelected ? Colors.white70 : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Book button with fare
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: _bookRide,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.turfGreen, Color(0xFF1a5f42)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.turfGreen.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _isLoadingRoute
                    ? const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Book Now',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _estimatedFare ?? '₱--',
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          // Change destination link
          Padding(
            padding: const EdgeInsets.all(12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _destinationLocation = null;
                  _routePoints = [];
                  _estimatedFare = null;
                  _estimatedDistance = null;
                  _estimatedDuration = null;
                });
              },
              child: Text(
                'Change destination',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.turfGreen,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
