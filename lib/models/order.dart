import 'cart_item.dart';

/// Order status enum
enum OrderStatus {
  pending,
  confirmed,
  preparing,
  onTheWay,
  delivered,
  cancelled,
}

/// Model class for orders
class Order {
  final String id;
  final String date;
  final String restaurantName;
  final String restaurantImage;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double discount;
  final OrderStatus status;
  final String? driverName;
  final String? driverPhone;
  final String? estimatedDelivery;

  Order({
    required this.id,
    required this.date,
    required this.restaurantName,
    required this.restaurantImage,
    required this.items,
    required this.subtotal,
    this.deliveryFee = 0,
    this.serviceFee = 0,
    this.discount = 0,
    this.status = OrderStatus.pending,
    this.driverName,
    this.driverPhone,
    this.estimatedDelivery,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get total => subtotal + deliveryFee + serviceFee - discount;

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.onTheWay:
        return 'On the Way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive =>
      status == OrderStatus.pending ||
      status == OrderStatus.confirmed ||
      status == OrderStatus.preparing ||
      status == OrderStatus.onTheWay;

  Order copyWith({
    String? id,
    String? date,
    String? restaurantName,
    String? restaurantImage,
    List<CartItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? serviceFee,
    double? discount,
    OrderStatus? status,
    String? driverName,
    String? driverPhone,
    String? estimatedDelivery,
  }) {
    return Order(
      id: id ?? this.id,
      date: date ?? this.date,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantImage: restaurantImage ?? this.restaurantImage,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      serviceFee: serviceFee ?? this.serviceFee,
      discount: discount ?? this.discount,
      status: status ?? this.status,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
    );
  }
}
