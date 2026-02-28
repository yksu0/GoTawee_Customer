import '../services/supabase_service.dart';
import '../models/order_model.dart';

class OrderRepository {
  final SupabaseService _supabaseService = SupabaseService();

  Future<List<OrderModel>> getUserOrders({String? status}) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      var query = _supabaseService
          .from('orders')
          .select('''
            *,
            restaurants!orders_restaurant_id_fkey(restaurant_name),
            riders!orders_rider_id_fkey(first_name, last_name, phone)
          ''')
          .eq('user_id', user.id);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query.order('created_at', ascending: false);

      return (response as List).map((json) {
        final orderJson = Map<String, dynamic>.from(json);
        
        if (json['restaurants'] != null) {
          orderJson['restaurant_name'] = json['restaurants']['restaurant_name'];
        }
        
        if (json['riders'] != null) {
          orderJson['rider_name'] = '${json['riders']['first_name']} ${json['riders']['last_name']}';
          orderJson['rider_phone'] = json['riders']['phone'];
        }
        
        return OrderModel.fromJson(orderJson);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await _supabaseService
          .from('orders')
          .select('''
            *,
            restaurants!orders_restaurant_id_fkey(restaurant_name),
            riders!orders_rider_id_fkey(first_name, last_name, phone),
            order_items(*)
          ''')
          .eq('id', orderId)
          .eq('user_id', user.id)
          .single();

      final orderJson = Map<String, dynamic>.from(response);
      
      if (response['restaurants'] != null) {
        orderJson['restaurant_name'] = response['restaurants']['restaurant_name'];
      }
      
      if (response['riders'] != null) {
        orderJson['rider_name'] = '${response['riders']['first_name']} ${response['riders']['last_name']}';
        orderJson['rider_phone'] = response['riders']['phone'];
      }

      if (response['order_items'] != null) {
        orderJson['items'] = response['order_items'];
      }

      return OrderModel.fromJson(orderJson);
    } catch (e) {
      return null;
    }
  }

  Future<OrderModel> createOrder({
    required String restaurantId,
    required String orderType,
    required double subtotal,
    required double deliveryFee,
    required double serviceFee,
    required double discount,
    required String paymentMethod,
    required String deliveryAddress,
    double? deliveryLatitude,
    double? deliveryLongitude,
    String? specialInstructions,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final totalAmount = subtotal + deliveryFee + serviceFee - discount;

      final orderData = {
        'user_id': user.id,
        'restaurant_id': restaurantId,
        'order_type': orderType,
        'status': 'pending',
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'service_fee': serviceFee,
        'discount': discount,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        'payment_status': 'pending',
        'delivery_address': deliveryAddress,
        'delivery_latitude': deliveryLatitude,
        'delivery_longitude': deliveryLongitude,
        'special_instructions': specialInstructions,
      };

      final orderResponse = await _supabaseService
          .from('orders')
          .insert(orderData)
          .select()
          .single();

      final orderId = orderResponse['id'];

      for (var item in items) {
        await _supabaseService.from('order_items').insert({
          'order_id': orderId,
          'menu_item_id': item['menu_item_id'],
          'item_name': item['item_name'],
          'quantity': item['quantity'],
          'price': item['price'],
          'total_price': item['total_price'],
          'special_instructions': item['special_instructions'],
          'customizations': item['customizations'],
        });
      }

      return OrderModel.fromJson(orderResponse);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _supabaseService.from('orders').update({
        'status': 'cancelled',
        'cancelled_at': DateTime.now().toIso8601String(),
        'cancellation_reason': reason,
      }).eq('id', orderId).eq('user_id', user.id);
    } catch (e) {
      rethrow;
    }
  }

  Stream<OrderModel> subscribeToOrder(String orderId) {
    return _supabaseService
        .client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .map((data) => OrderModel.fromJson(data.first));
  }
}
