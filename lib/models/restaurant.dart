class Restaurant {
  final String id;
  final String ownerId;
  final String restaurantName;
  final String businessName;
  final String address;
  final String phone;
  final String email;
  final String? tin;
  final String? businessPermit;
  final Map<String, dynamic>? operatingHours;
  final bool isActive;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double? rating;
  final int? totalRatings;
  final String? imageUrl;
  final String? description;
  final double? latitude;
  final double? longitude;

  Restaurant({
    required this.id,
    required this.ownerId,
    required this.restaurantName,
    required this.businessName,
    required this.address,
    required this.phone,
    required this.email,
    this.tin,
    this.businessPermit,
    this.operatingHours,
    this.isActive = true,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.rating,
    this.totalRatings,
    this.imageUrl,
    this.description,
    this.latitude,
    this.longitude,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      restaurantName: json['restaurant_name'] as String,
      businessName: json['business_name'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      tin: json['tin'] as String?,
      businessPermit: json['business_permit'] as String?,
      operatingHours: json['operating_hours'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      totalRatings: json['total_ratings'] as int?,
      imageUrl: json['image_url'] as String?,
      description: json['description'] as String?,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'restaurant_name': restaurantName,
      'business_name': businessName,
      'address': address,
      'phone': phone,
      'email': email,
      'tin': tin,
      'business_permit': businessPermit,
      'operating_hours': operatingHours,
      'is_active': isActive,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'rating': rating,
      'total_ratings': totalRatings,
      'image_url': imageUrl,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Restaurant copyWith({
    String? id,
    String? ownerId,
    String? restaurantName,
    String? businessName,
    String? address,
    String? phone,
    String? email,
    String? tin,
    String? businessPermit,
    Map<String, dynamic>? operatingHours,
    bool? isActive,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? rating,
    int? totalRatings,
    String? imageUrl,
    String? description,
    double? latitude,
    double? longitude,
  }) {
    return Restaurant(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      restaurantName: restaurantName ?? this.restaurantName,
      businessName: businessName ?? this.businessName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      tin: tin ?? this.tin,
      businessPermit: businessPermit ?? this.businessPermit,
      operatingHours: operatingHours ?? this.operatingHours,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
