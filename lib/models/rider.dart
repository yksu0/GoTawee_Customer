class Rider {
  final String id;
  final String? authId;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String? profileImageUrl;
  final String vehicleType;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehiclePlateNumber;
  final String vehicleColor;
  final bool serviceFoodDelivery;
  final bool serviceRideHailing;
  final bool isActive;
  final bool isOnline;
  final bool isVerified;
  final String verificationStatus;
  final double rating;
  final int totalRatings;
  final int totalDeliveries;
  final int totalRides;
  final double completionRate;
  final double cancellationRate;
  final double? currentLatitude;
  final double? currentLongitude;
  final DateTime? lastLocationUpdate;
  final String? address;
  final String city;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;
  final DateTime? verifiedAt;

  Rider({
    required this.id,
    this.authId,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.profileImageUrl,
    required this.vehicleType,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehiclePlateNumber,
    required this.vehicleColor,
    this.serviceFoodDelivery = true,
    this.serviceRideHailing = true,
    this.isActive = true,
    this.isOnline = false,
    this.isVerified = false,
    this.verificationStatus = 'pending',
    this.rating = 0.0,
    this.totalRatings = 0,
    this.totalDeliveries = 0,
    this.totalRides = 0,
    this.completionRate = 100.0,
    this.cancellationRate = 0.0,
    this.currentLatitude,
    this.currentLongitude,
    this.lastLocationUpdate,
    this.address,
    this.city = 'General Santos City',
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
    this.verifiedAt,
  });

  String get fullName => '$firstName $lastName';

  factory Rider.fromJson(Map<String, dynamic> json) {
    return Rider(
      id: json['id'] as String,
      authId: json['auth_id'] as String?,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      phone: json['phone'] as String,
      profileImageUrl: json['profile_image_url'] as String?,
      vehicleType: json['vehicle_type'] as String,
      vehicleBrand: json['vehicle_brand'] as String,
      vehicleModel: json['vehicle_model'] as String,
      vehiclePlateNumber: json['vehicle_plate_number'] as String,
      vehicleColor: json['vehicle_color'] as String,
      serviceFoodDelivery: json['service_food_delivery'] as bool? ?? true,
      serviceRideHailing: json['service_ride_hailing'] as bool? ?? true,
      isActive: json['is_active'] as bool? ?? true,
      isOnline: json['is_online'] as bool? ?? false,
      isVerified: json['is_verified'] as bool? ?? false,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : 0.0,
      totalRatings: json['total_ratings'] as int? ?? 0,
      totalDeliveries: json['total_deliveries'] as int? ?? 0,
      totalRides: json['total_rides'] as int? ?? 0,
      completionRate: json['completion_rate'] != null ? (json['completion_rate'] as num).toDouble() : 100.0,
      cancellationRate: json['cancellation_rate'] != null ? (json['cancellation_rate'] as num).toDouble() : 0.0,
      currentLatitude: json['current_latitude'] != null ? (json['current_latitude'] as num).toDouble() : null,
      currentLongitude: json['current_longitude'] != null ? (json['current_longitude'] as num).toDouble() : null,
      lastLocationUpdate: json['last_location_update'] != null ? DateTime.parse(json['last_location_update'] as String) : null,
      address: json['address'] as String?,
      city: json['city'] as String? ?? 'General Santos City',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastLoginAt: json['last_login_at'] != null ? DateTime.parse(json['last_login_at'] as String) : null,
      verifiedAt: json['verified_at'] != null ? DateTime.parse(json['verified_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'auth_id': authId,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'profile_image_url': profileImageUrl,
      'vehicle_type': vehicleType,
      'vehicle_brand': vehicleBrand,
      'vehicle_model': vehicleModel,
      'vehicle_plate_number': vehiclePlateNumber,
      'vehicle_color': vehicleColor,
      'service_food_delivery': serviceFoodDelivery,
      'service_ride_hailing': serviceRideHailing,
      'is_active': isActive,
      'is_online': isOnline,
      'is_verified': isVerified,
      'verification_status': verificationStatus,
      'rating': rating,
      'total_ratings': totalRatings,
      'total_deliveries': totalDeliveries,
      'total_rides': totalRides,
      'completion_rate': completionRate,
      'cancellation_rate': cancellationRate,
      'current_latitude': currentLatitude,
      'current_longitude': currentLongitude,
      'last_location_update': lastLocationUpdate?.toIso8601String(),
      'address': address,
      'city': city,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'verified_at': verifiedAt?.toIso8601String(),
    };
  }
}
