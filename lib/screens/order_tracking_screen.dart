import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../constants/app_colors.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';
import '../providers/user_provider.dart';
import 'package:provider/provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final OrderRepository _orderRepo = OrderRepository();
  OrderModel? _order;
  bool _isLoading = true;
  String? _error;
  StreamSubscription? _subscription;

  final List<Map<String, dynamic>> _statusSteps = [
    {'key': 'pending', 'title': 'Order Placed', 'icon': Icons.receipt_long},
    {'key': 'preparing', 'title': 'Preparing Food', 'icon': Icons.restaurant},
    {'key': 'picked_up', 'title': 'On the Way', 'icon': Icons.delivery_dining},
    {'key': 'delivered', 'title': 'Delivered', 'icon': Icons.home},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrder();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String? get _orderId {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    return args?['orderId'] as String?;
  }

  Future<void> _loadOrder() async {
    final orderId = _orderId;
    if (orderId == null) {
      setState(() {
        _error = 'No order ID provided';
        _isLoading = false;
      });
      return;
    }

    try {
      final order = await _orderRepo.getOrderById(orderId);
      if (mounted) {
        setState(() {
          _order = order;
          _isLoading = false;
        });
        // Subscribe to real-time updates
        _subscribeToUpdates(orderId);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _subscribeToUpdates(String orderId) {
    _subscription?.cancel();
    _subscription = _orderRepo.subscribeToOrder(orderId).listen(
      (updatedOrder) {
        if (mounted) {
          setState(() => _order = updatedOrder);
        }
      },
      onError: (e) {
        // Silently ignore stream errors — the initial fetch data is still shown
      },
    );
  }

  int get _currentStepIndex {
    if (_order == null) return 0;
    switch (_order!.status) {
      case 'pending':
        return 0;
      case 'accepted':
        return 0; // still in "order placed" phase
      case 'preparing':
        return 1;
      case 'ready':
        return 2;
      case 'picked_up':
        return 2;
      case 'delivered':
        return 3;
      case 'cancelled':
        return -1;
      default:
        return 0;
    }
  }

  String _generateOrderNumber() {
    if (_order == null) return '#GO-0000';
    final shortId = _order!.id.replaceAll('-', '').substring(0, 4).toUpperCase();
    final month = _order!.createdAt.month.toString().padLeft(2, '0');
    return '#GO-$month-$shortId';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final amPm = date.hour >= 12 ? 'PM' : 'AM';
    final min = date.minute.toString().padLeft(2, '0');
    return '$hour:$min $amPm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          _buildBackgroundShapes(),
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.turfGreen))
                : _error != null
                    ? _buildErrorState()
                    : _order == null
                        ? _buildErrorState()
                        : RefreshIndicator(
                            color: AppColors.turfGreen,
                            onRefresh: _loadOrder,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                children: [
                                  _buildHeader(),
                                  _buildStatusSection(),
                                  if (_order!.isCancelled)
                                    _buildCancelledInfo()
                                  else
                                    _buildTimeline(),
                                  if (_currentStepIndex >= 2 && !_order!.isCancelled) ...[
                                    const SizedBox(height: 16),
                                    _buildMapSection(),
                                    if (_order!.riderName != null) _buildDriverSection(),
                                  ],
                                  _buildOrderDetails(),
                                  _buildDeliveryAddress(),
                                  _buildSupportSection(),
                                  const SizedBox(height: 100),
                                ],
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundShapes() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -80,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.amberFlame.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, size: 50, color: Colors.red),
          ),
          const SizedBox(height: 24),
          Text(
            'Order Not Found',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error ?? 'Could not load order details.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: AppColors.turfGreen),
                ),
                child: Text(
                  'Go Back',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.turfGreen),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _loadOrder();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(
                  'Retry',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                    ],
                  ),
                  child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Need Help?',
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Order Number',
            style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
          ),
          Text(
            _generateOrderNumber(),
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, size: 20, color: AppColors.turfGreen),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Delivery',
                      style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF666666)),
                    ),
                    Text(
                      _order!.estimatedDeliveryTime ?? '25-30 minutes',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.turfGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    final statusInfo = _getStatusInfo();
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _order!.isCancelled
                    ? [Colors.red, Colors.red.withValues(alpha: 0.7)]
                    : [AppColors.turfGreen, AppColors.turfGreen.withValues(alpha: 0.7)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(statusInfo['icon'] as IconData, size: 40, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            statusInfo['title'] as String,
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            statusInfo['subtitle'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusInfo() {
    if (_order == null) {
      return {'icon': Icons.hourglass_empty, 'title': 'Loading...', 'subtitle': 'Please wait'};
    }
    switch (_order!.status) {
      case 'pending':
        return {'icon': Icons.receipt_long, 'title': 'Order Placed', 'subtitle': 'Waiting for restaurant to accept your order'};
      case 'accepted':
        return {'icon': Icons.check_circle, 'title': 'Order Accepted', 'subtitle': 'The restaurant has accepted your order'};
      case 'preparing':
        return {'icon': Icons.restaurant, 'title': 'Preparing Your Order', 'subtitle': 'The restaurant is carefully preparing your food'};
      case 'ready':
        return {'icon': Icons.check_circle, 'title': 'Ready for Pickup', 'subtitle': 'Your order is ready and waiting for a rider'};
      case 'picked_up':
        return {'icon': Icons.delivery_dining, 'title': 'On the Way', 'subtitle': 'Your rider is heading to your location'};
      case 'delivered':
        return {'icon': Icons.check_circle, 'title': 'Delivered!', 'subtitle': 'Your order has been delivered. Enjoy your meal!'};
      case 'cancelled':
        return {'icon': Icons.cancel, 'title': 'Cancelled', 'subtitle': _order!.cancellationReason ?? 'This order was cancelled'};
      default:
        return {'icon': Icons.hourglass_empty, 'title': 'Processing', 'subtitle': 'Please wait...'};
    }
  }

  Widget _buildCancelledInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cancel_outlined, size: 40, color: Colors.red),
          const SizedBox(height: 12),
          Text(
            'Order Cancelled',
            style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.red),
          ),
          if (_order!.cancellationReason != null) ...[
            const SizedBox(height: 8),
            Text(
              _order!.cancellationReason!,
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF666666)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final step = _currentStepIndex;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15),
        ],
      ),
      child: Column(
        children: List.generate(_statusSteps.length, (index) {
          final s = _statusSteps[index];
          final isCompleted = index < step;
          final isActive = index == step;
          final isLast = index == _statusSteps.length - 1;

          // Determine the time string for each step
          String timeStr = '';
          if (isCompleted || isActive) {
            if (index == 0 && _order != null) {
              timeStr = _formatTime(_order!.createdAt);
            } else if (index == 1 && _order?.preparingAt != null) {
              timeStr = _formatTime(_order!.preparingAt!);
            } else if (index == 2 && _order?.pickedUpAt != null) {
              timeStr = _formatTime(_order!.pickedUpAt!);
            } else if (index == 3 && _order?.deliveredAt != null) {
              timeStr = _formatTime(_order!.deliveredAt!);
            } else if (isActive) {
              timeStr = 'In progress...';
            }
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted || isActive ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : s['icon'] as IconData,
                      size: 16,
                      color: isCompleted || isActive ? Colors.white : const Color(0xFF999999),
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 40,
                      color: isCompleted ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s['title'] as String,
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isCompleted || isActive ? AppColors.evergreen : const Color(0xFF999999),
                        ),
                      ),
                      if (timeStr.isNotEmpty)
                        Text(
                          timeStr,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            color: isActive ? AppColors.turfGreen : const Color(0xFF999999),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMapSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.map, size: 48, color: Colors.grey),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.navigation, size: 16, color: AppColors.turfGreen),
                    const SizedBox(width: 6),
                    Text(
                      'Rider on the way',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverSection() {
    final initials = (_order!.riderName ?? 'R')
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: AppColors.amberFlame,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.evergreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _order!.riderName ?? 'Rider',
                      style: GoogleFonts.montserrat(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                    if (_order!.riderPhone != null)
                      Text(
                        _order!.riderPhone!,
                        style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF999999)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDriverAction(Icons.phone, 'Call Driver', () {})),
              const SizedBox(width: 12),
              Expanded(child: _buildDriverAction(Icons.message, 'Message', () {})),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriverAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.turfGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: AppColors.turfGreen),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.turfGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetails() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_bag_outlined, color: AppColors.turfGreen),
              const SizedBox(width: 8),
              Text(
                'Order Details',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.restaurant, color: AppColors.turfGreen),
              ),
              const SizedBox(width: 12),
              Text(
                _order!.restaurantName ?? 'Restaurant',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.evergreen,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          // Show real order items if available
          if (_order!.items != null && _order!.items!.isNotEmpty)
            ..._order!.items!.map((item) => _buildOrderItem(
                  '${item.quantity}×',
                  item.itemName,
                  '₱${item.totalPrice.toStringAsFixed(0)}',
                ))
          else
            Text(
              'Order items not available',
              style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF999999)),
            ),
          const Divider(height: 24),
          _buildSummaryRow('Subtotal', '₱${_order!.subtotal.toStringAsFixed(0)}'),
          _buildSummaryRow('Delivery Fee', '₱${_order!.deliveryFee.toStringAsFixed(0)}'),
          _buildSummaryRow('Service Fee', '₱${_order!.serviceFee.toStringAsFixed(0)}'),
          if (_order!.discount > 0)
            _buildSummaryRow('Discount', '-₱${_order!.discount.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.montserrat(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.evergreen,
                ),
              ),
              Text(
                '₱${_order!.totalAmount.toStringAsFixed(0)}',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.turfGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(String qty, String name, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            qty,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.turfGreen,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.montserrat(fontSize: 13, color: AppColors.evergreen),
            ),
          ),
          Text(
            price,
            style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF666666))),
          Text(value, style: GoogleFonts.montserrat(fontSize: 13, color: AppColors.evergreen)),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress() {
    final userProvider = context.read<UserProvider>();
    final address = _order!.deliveryAddress.isNotEmpty
        ? _order!.deliveryAddress
        : userProvider.user?.address ?? 'No address available';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: AppColors.turfGreen),
              const SizedBox(width: 8),
              Text(
                'Delivery Address',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.home_outlined, color: AppColors.turfGreen, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Home',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                    Text(
                      address,
                      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF666666)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSupportSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.turfGreen.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.turfGreen.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.help_outline, color: AppColors.turfGreen, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            'Need Help?',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Have questions or concerns about your order?',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 13, color: const Color(0xFF666666)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.turfGreen,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Contact Support',
              style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
