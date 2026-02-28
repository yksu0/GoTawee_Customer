import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';

/// Cart state management provider
/// Manages cart items, totals, and promo codes across the app
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String? _promoCode;
  double _promoDiscount = 0;
  String? _restaurantId;
  String? _restaurantName;

  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
  String? get promoCode => _promoCode;
  double get promoDiscount => _promoDiscount;
  String? get restaurantId => _restaurantId;
  String? get restaurantName => _restaurantName;

  double get subtotal => _items.fold(0, (sum, item) => sum + item.totalPrice);
  double get deliveryFee => subtotal >= 1250 ? 0 : 150;
  double get serviceFee => 25;
  double get total => subtotal + deliveryFee + serviceFee - _promoDiscount;

  // Add item to cart
  void addItem(CartItem item, {String? restaurantId, String? restaurantName}) {
    // If adding from a different restaurant, clear existing items
    if (restaurantId != null && _restaurantId != null && _restaurantId != restaurantId) {
      _items.clear();
      _promoCode = null;
      _promoDiscount = 0;
    }
    if (restaurantId != null) {
      _restaurantId = restaurantId;
      _restaurantName = restaurantName;
    }
    final existingIndex = _items.indexWhere((i) => i.id == item.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  // Remove item from cart
  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  // Update item quantity
  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  // Increment item quantity
  void incrementQuantity(String itemId) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  // Decrement item quantity
  void decrementQuantity(String itemId) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Clear all items
  void clearCart() {
    _items.clear();
    _restaurantId = null;
    _restaurantName = null;
    _promoCode = null;
    _promoDiscount = 0;
    notifyListeners();
  }

  // Apply promo code
  bool applyPromoCode(String code) {
    final upperCode = code.trim().toUpperCase();
    
    // Validate promo codes
    if (upperCode == 'WELCOME50') {
      _promoCode = upperCode;
      _promoDiscount = 125;
      notifyListeners();
      return true;
    } else if (upperCode == 'SAVE20') {
      _promoCode = upperCode;
      _promoDiscount = 50;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  // Remove promo code
  void removePromoCode() {
    _promoCode = null;
    _promoDiscount = 0;
    notifyListeners();
  }

  // Get item by ID
  CartItem? getItem(String itemId) {
    try {
      return _items.firstWhere((item) => item.id == itemId);
    } catch (_) {
      return null;
    }
  }

  // Check if item is in cart
  bool containsItem(String itemId) {
    return _items.any((item) => item.id == itemId);
  }
}
