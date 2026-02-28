import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'dart:async';
import '../constants/app_colors.dart';

enum RideStatus { booked, enRoute, pickup, inProgress, complete }

class RideTrackingScreen extends StatefulWidget {
  const RideTrackingScreen({super.key});

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  final MapController _mapController = MapController();

  RideStatus _currentStatus = RideStatus.enRoute;
  int _etaMinutes = 5;
  Timer? _etaTimer;
  Timer? _driverSimTimer;
  bool _showEmergencyModal = false;

  // Map state
  LatLng? _pickupLocation;
  LatLng? _destinationLocation;
  LatLng? _driverLocation;
  List<LatLng> _routePoints = [];

  // Default location (Bongao, Tawi-Tawi)
  static const LatLng _defaultLocation = LatLng(5.0292, 119.7731);

  final Map<String, dynamic> _driverInfo = {
    'name': 'Carlos Santos',
    'rating': 4.9,
    'rides': 245,
    'vehicle': 'Honda Click 125i',
    'plate': 'ABC-1234',
    'photo': null,
  };

  final Map<String, dynamic> _tripInfo = {
    'pickup': 'Current Location',
    'destination': 'Selected Destination',
    'distance': '5.2 km',
    'duration': '12 min',
    'fare': '₱45',
  };

  @override
  void initState() {
    super.initState();
    _initTracking();
  }

  @override
  void dispose() {
    _etaTimer?.cancel();
    _driverSimTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _initTracking() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        final pickup = args['pickup'] as LatLng?;
        final destination = args['destination'] as LatLng?;

        setState(() {
          _pickupLocation = pickup;
          _destinationLocation = destination;
          _tripInfo['distance'] = args['distance'] ?? '5.2 km';
          _tripInfo['duration'] = args['duration'] ?? '12 min';
          _tripInfo['fare'] = '₱${(args['fare'] as double?)?.toStringAsFixed(0) ?? '45'}';
        });

        if (_pickupLocation != null && _destinationLocation != null) {
          _generateRoute();
          _startDriverSimulation();
        }
      } else {
        _pickupLocation = _defaultLocation;
        _destinationLocation = const LatLng(5.0275, 119.7695);
        _generateRoute();
        _startDriverSimulation();
      }

      _startEtaCountdown();
    });
  }

  void _generateRoute() {
    if (_pickupLocation == null || _destinationLocation == null) return;

    final midLat = (_pickupLocation!.latitude + _destinationLocation!.latitude) / 2;
    final midLng = (_pickupLocation!.longitude + _destinationLocation!.longitude) / 2;

    final routePoints = <LatLng>[
      _pickupLocation!,
      LatLng(midLat + 0.002, midLng - 0.001),
      LatLng(midLat, midLng),
      LatLng(midLat - 0.001, midLng + 0.002),
      _destinationLocation!,
    ];

    setState(() {
      _driverLocation = LatLng(
        _pickupLocation!.latitude + 0.008,
        _pickupLocation!.longitude + 0.005,
      );

      _routePoints = routePoints;
    });

    _fitMapToRoute();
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

    if (_driverLocation != null) {
      if (_driverLocation!.latitude < minLat) minLat = _driverLocation!.latitude;
      if (_driverLocation!.latitude > maxLat) maxLat = _driverLocation!.latitude;
      if (_driverLocation!.longitude < minLng) minLng = _driverLocation!.longitude;
      if (_driverLocation!.longitude > maxLng) maxLng = _driverLocation!.longitude;
    }

    final bounds = LatLngBounds(
      LatLng(minLat - 0.005, minLng - 0.005),
      LatLng(maxLat + 0.005, maxLng + 0.005),
    );

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(80),
      ),
    );
  }

  void _startDriverSimulation() {
    _driverSimTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_driverLocation == null || _pickupLocation == null) return;

      final targetLocation = _currentStatus == RideStatus.inProgress
          ? _destinationLocation!
          : _pickupLocation!;

      final latDiff = targetLocation.latitude - _driverLocation!.latitude;
      final lngDiff = targetLocation.longitude - _driverLocation!.longitude;
      final distance = (latDiff.abs() + lngDiff.abs());

      if (distance < 0.001) {
        if (_currentStatus == RideStatus.enRoute) {
          _updateStatus(RideStatus.pickup);
        } else if (_currentStatus == RideStatus.inProgress) {
          _updateStatus(RideStatus.complete);
          timer.cancel();
        }
        return;
      }

      setState(() {
        _driverLocation = LatLng(
          _driverLocation!.latitude + (latDiff * 0.15),
          _driverLocation!.longitude + (lngDiff * 0.15),
        );
      });
    });
  }

  void _startEtaCountdown() {
    _etaTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_etaMinutes > 1) {
        setState(() {
          _etaMinutes--;
        });
      } else {
        timer.cancel();
        if (_currentStatus == RideStatus.enRoute) {
          _updateStatus(RideStatus.pickup);
        }
      }
    });
  }

  void _updateStatus(RideStatus status) {
    setState(() {
      _currentStatus = status;
    });

    if (status == RideStatus.pickup) {
      setState(() => _etaMinutes = 12);
    } else if (status == RideStatus.complete) {
      Navigator.pushReplacementNamed(context, '/ride-complete');
    }
  }

  void _startTrip() {
    _updateStatus(RideStatus.inProgress);
  }

  String get _statusText {
    switch (_currentStatus) {
      case RideStatus.booked:
        return 'Ride Booked';
      case RideStatus.enRoute:
        return 'Driver En Route';
      case RideStatus.pickup:
        return 'Driver Arrived';
      case RideStatus.inProgress:
        return 'On Your Way';
      case RideStatus.complete:
        return 'Trip Complete';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          _buildMap(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const Spacer(),
                _buildBottomSheet(),
              ],
            ),
          ),
          if (_showEmergencyModal) _buildEmergencyModal(),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _pickupLocation ?? _defaultLocation,
        initialZoom: 15,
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
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person_pin_circle, color: Colors.white, size: 22),
                ),
              ),
            if (_destinationLocation != null)
              Marker(
                point: _destinationLocation!,
                width: 40,
                height: 50,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.amberFlame,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.flag, color: Colors.white, size: 18),
                    ),
                    Container(
                      width: 3,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.amberFlame,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            if (_driverLocation != null)
              Marker(
                point: _driverLocation!,
                width: 50,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.two_wheeler, color: AppColors.turfGreen, size: 28),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.evergreen),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.turfGreen,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.turfGreen.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _statusText,
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (_pickupLocation != null && _destinationLocation != null) {
                _fitMapToRoute();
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
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(Icons.center_focus_strong, size: 20, color: AppColors.turfGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.access_time, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentStatus == RideStatus.pickup
                            ? 'Driver has arrived!'
                            : _currentStatus == RideStatus.inProgress
                                ? 'Arriving in'
                                : 'Driver arriving in',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        _currentStatus == RideStatus.pickup
                            ? 'Meet at pickup point'
                            : '$_etaMinutes min',
                        style: GoogleFonts.montserrat(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.evergreen,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _tripInfo['fare'] ?? '₱45',
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.turfGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 32, color: AppColors.turfGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _driverInfo['name'] as String,
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.evergreen,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: AppColors.amberFlame),
                        const SizedBox(width: 4),
                        Text(
                          '${_driverInfo['rating']} • ${_driverInfo['rides']} rides',
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${_driverInfo['vehicle']} • ${_driverInfo['plate']}',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.turfGreen,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _buildActionButton(Icons.chat_bubble_outline, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Chat with driver', style: GoogleFonts.montserrat()),
                        backgroundColor: AppColors.turfGreen,
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  _buildActionButton(Icons.phone, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Calling driver...', style: GoogleFonts.montserrat()),
                        backgroundColor: AppColors.turfGreen,
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_currentStatus == RideStatus.pickup)
            GestureDetector(
              onTap: _startTrip,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.turfGreen,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.turfGreen.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Start Trip',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: () => setState(() => _showEmergencyModal = true),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Emergency',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.turfGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.turfGreen, size: 22),
      ),
    );
  }

  Widget _buildEmergencyModal() {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                'Emergency Assistance',
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.evergreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you in an emergency situation? We will alert local authorities and our support team.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showEmergencyModal = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.evergreen,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _showEmergencyModal = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Emergency services notified', style: GoogleFonts.montserrat()),
                            backgroundColor: Colors.red,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Call Emergency',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
