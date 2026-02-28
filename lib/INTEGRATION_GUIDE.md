# Supabase Integration Guide - Customer App

## Overview
This customer app is part of a **3-app ecosystem** sharing one Supabase database:
1. **Customer App** (this app) - Food delivery & ride hailing for customers
2. **Merchant App** - Restaurant management
3. **Rider App** - Delivery & ride services

## Database Architecture

### Shared Tables
All three apps use the same database with these main tables:

#### **users** (Customer profiles)
- `id` (UUID) - Primary key
- `auth_id` (UUID) - Links to Supabase Auth
- `email`, `first_name`, `last_name`, `phone`
- `avatar_url`, `created_at`, `updated_at`

#### **restaurants** (Merchant data)
- `id` (UUID) - Primary key
- `owner_id` (UUID) - Links to merchant auth
- `restaurant_name`, `business_name`, `address`
- `phone`, `email`, `operating_hours`
- `is_active`, `is_verified`
- `latitude`, `longitude` (for location-based features)

#### **riders** (Delivery drivers)
- `id` (UUID) - Primary key
- `auth_id` (UUID) - Links to rider auth
- `first_name`, `last_name`, `email`, `phone`
- `vehicle_type`, `vehicle_brand`, `vehicle_model`, `vehicle_plate_number`
- `service_food_delivery`, `service_ride_hailing`
- `is_active`, `is_online`, `is_verified`
- `rating`, `total_deliveries`, `total_rides`
- `current_latitude`, `current_longitude` (real-time tracking)

#### **orders** (Food delivery orders)
- `id` (UUID) - Primary key
- `user_id` (UUID) - Customer who placed order
- `restaurant_id` (UUID) - Restaurant fulfilling order
- `rider_id` (UUID) - Assigned rider
- `order_type` ('delivery' or 'pickup')
- `status` ('pending', 'accepted', 'preparing', 'ready', 'picked_up', 'delivered', 'cancelled')
- `subtotal`, `delivery_fee`, `service_fee`, `discount`, `total_amount`
- `payment_method`, `payment_status`
- `delivery_address`, `delivery_latitude`, `delivery_longitude`
- Timestamps: `accepted_at`, `preparing_at`, `ready_at`, `picked_up_at`, `delivered_at`

#### **order_items** (Items in each order)
- `id` (UUID) - Primary key
- `order_id` (UUID) - Links to orders table
- `menu_item_id` (UUID) - Links to menu items
- `item_name`, `quantity`, `price`, `total_price`
- `special_instructions`, `customizations`

#### **rides** (Ride hailing bookings)
- `id` (UUID) - Primary key
- `user_id` (UUID) - Customer requesting ride
- `rider_id` (UUID) - Assigned rider
- `ride_type` ('standard', 'premium', etc.)
- `status` ('pending', 'accepted', 'arrived', 'in_progress', 'completed', 'cancelled')
- `pickup_address`, `pickup_latitude`, `pickup_longitude`
- `dropoff_address`, `dropoff_latitude`, `dropoff_longitude`
- `base_fare`, `distance_fare`, `time_fare`, `total_fare`
- `payment_method`, `payment_status`

## Models Created

### Core Models
- **`User`** (`lib/models/user.dart`) - Customer profile
- **`Restaurant`** (`lib/models/restaurant.dart`) - Restaurant data
- **`Rider`** (`lib/models/rider.dart`) - Rider/driver data
- **`OrderModel`** (`lib/models/order_model.dart`) - Food delivery orders
- **`OrderItem`** - Individual items in an order

### Existing Models (Keep for UI)
- **`Order`** (`lib/models/order.dart`) - UI-focused order model
- **`CartItem`** (`lib/models/cart_item.dart`) - Shopping cart items

## Repositories Created

### **AuthRepository** (`lib/repositories/auth_repository.dart`)
Handles customer authentication:
```dart
- signUp() - Register new customer
- signIn() - Login customer
- signOut() - Logout
- getUserProfile() - Get customer profile from users table
- updateUserProfile() - Update customer info
```

### **RestaurantRepository** (`lib/repositories/restaurant_repository.dart`)
Manages restaurant data:
```dart
- getAllRestaurants() - Get all active restaurants
- getRestaurantById() - Get specific restaurant
- getNearbyRestaurants() - Find restaurants near customer location
- searchRestaurants() - Search by name
```

### **OrderRepository** (`lib/repositories/order_repository.dart`)
Manages food delivery orders:
```dart
- getUserOrders() - Get customer's order history
- getOrderById() - Get specific order details
- createOrder() - Place new food order
- cancelOrder() - Cancel pending order
- subscribeToOrder() - Real-time order status updates
```

### **RiderRepository** (`lib/repositories/rider_repository.dart`)
Manages rider data:
```dart
- getAvailableRiders() - Find online riders nearby
- getRiderById() - Get rider details
- getNearestAvailableRider() - Find closest available rider
- subscribeToRiderLocation() - Real-time rider location tracking
```

## How to Use in Screens

### Example 1: Load Nearby Restaurants
```dart
import 'package:gotawee/repositories/restaurant_repository.dart';

final restaurantRepo = RestaurantRepository();

Future<void> loadRestaurants() async {
  try {
    final restaurants = await restaurantRepo.getNearbyRestaurants(
      latitude: 6.1164, // Customer's location
      longitude: 125.1716,
      radiusKm: 5,
    );
    
    setState(() {
      _restaurants = restaurants;
    });
  } catch (e) {
    print('Error loading restaurants: $e');
  }
}
```

### Example 2: Place an Order
```dart
import 'package:gotawee/repositories/order_repository.dart';

final orderRepo = OrderRepository();

Future<void> placeOrder() async {
  try {
    final order = await orderRepo.createOrder(
      restaurantId: 'restaurant-uuid',
      orderType: 'delivery',
      subtotal: 500.0,
      deliveryFee: 50.0,
      serviceFee: 20.0,
      discount: 0.0,
      paymentMethod: 'cash',
      deliveryAddress: 'Old Housing, Bongao',
      deliveryLatitude: 6.1164,
      deliveryLongitude: 125.1716,
      items: [
        {
          'menu_item_id': 'item-uuid',
          'item_name': 'Chicken Adobo Rice',
          'quantity': 2,
          'price': 249.0,
          'total_price': 498.0,
        },
      ],
    );
    
    print('Order placed: ${order.id}');
  } catch (e) {
    print('Error placing order: $e');
  }
}
```

### Example 3: Track Order in Real-Time
```dart
import 'package:gotawee/repositories/order_repository.dart';

final orderRepo = OrderRepository();
StreamSubscription? _orderSubscription;

void trackOrder(String orderId) {
  _orderSubscription = orderRepo.subscribeToOrder(orderId).listen((order) {
    setState(() {
      _currentOrder = order;
      _orderStatus = order.statusText;
    });
  });
}

@override
void dispose() {
  _orderSubscription?.cancel();
  super.dispose();
}
```

### Example 4: Get User Profile
```dart
import 'package:gotawee/repositories/auth_repository.dart';

final authRepo = AuthRepository();

Future<void> loadUserProfile() async {
  try {
    final profile = await authRepo.getUserProfile();
    if (profile != null) {
      final user = User.fromJson(profile);
      print('Welcome ${user.fullName}!');
    }
  } catch (e) {
    print('Error loading profile: $e');
  }
}
```

## Screens to Update

### Priority 1: Core Functionality
1. **`merchant_detail_screen.dart`** - Load real restaurant data and menu items
2. **`orders_screen.dart`** - Display real order history from database
3. **`order_tracking_screen.dart`** - Real-time order status and rider location
4. **`cart_screen.dart`** - Place orders to database when checkout

### Priority 2: Discovery & Search
5. **`nearby_merchants_screen.dart`** - Show nearby restaurants from database
6. **`search_screen.dart`** - Search restaurants and menu items
7. **`main.dart`** (HomePage) - Load featured restaurants

### Priority 3: Ride Hailing
8. **`ride_booking_screen.dart`** - Create ride bookings
9. **`ride_tracking_screen.dart`** - Track rider location
10. **`ride_home_screen.dart`** - Show available riders

### Priority 4: User Profile
11. **`profile_screen.dart`** - Display and edit user profile from database

## Real-Time Features

### Order Status Updates
```dart
// Subscribe to order changes
orderRepo.subscribeToOrder(orderId).listen((order) {
  // Update UI when order status changes
  // Merchant updates: pending -> accepted -> preparing -> ready
  // Rider updates: ready -> picked_up -> delivered
});
```

### Rider Location Tracking
```dart
// Track rider's real-time location
riderRepo.subscribeToRiderLocation(riderId).listen((rider) {
  // Update map marker with rider's current position
  updateMapMarker(rider.currentLatitude, rider.currentLongitude);
});
```

## Security Notes

- **Row Level Security (RLS)** is enabled on all tables
- Customers can only access their own orders and profile
- Riders and merchants have separate RLS policies
- All queries use `auth.uid()` to enforce user-specific access

## Next Steps

1. **Update screens** to use repositories instead of mock data
2. **Add menu items table** and repository for restaurant menus
3. **Implement real-time notifications** for order updates
4. **Add ride booking** functionality with rider matching
5. **Implement payment processing** integration
6. **Add order rating** and review system

## Testing

Test with real data:
1. Sign up as a customer
2. Browse restaurants (need to add restaurant data via merchant app)
3. Place an order
4. Track order status
5. View order history

## Common Queries

### Get active orders
```dart
final activeOrders = await orderRepo.getUserOrders(status: 'pending');
```

### Search restaurants
```dart
final results = await restaurantRepo.searchRestaurants('pizza');
```

### Find nearest rider
```dart
final rider = await riderRepo.getNearestAvailableRider(
  latitude: 6.1164,
  longitude: 125.1716,
  serviceFoodDelivery: true,
);
```
