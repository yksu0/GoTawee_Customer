import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../models/restaurant.dart';
import '../providers/cart_provider.dart';
import '../repositories/menu_repository.dart';
import '../repositories/restaurant_repository.dart';
import '../widgets/cached_image.dart';
import '../widgets/skeleton_loader.dart';

class MerchantDetailScreen extends StatefulWidget {
  const MerchantDetailScreen({super.key});

  @override
  State<MerchantDetailScreen> createState() => _MerchantDetailScreenState();
}

class _MerchantDetailScreenState extends State<MerchantDetailScreen> {
  bool _isFavorite = false;
  int _selectedCategoryIndex = 0;
  final Set<String> _animatingItems = {};

  final MenuRepository _menuRepo = MenuRepository();
  final RestaurantRepository _restaurantRepo = RestaurantRepository();

  bool _isLoading = true;
  String? _error;
  Restaurant? _restaurant;
  List<MenuCategory> _categories = [];
  List<MenuItem> _allMenuItems = [];
  String? _restaurantId;
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _restaurantId = args['restaurantId'] as String?;
      }
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (_restaurantId == null) {
      setState(() {
        _error = 'No restaurant specified';
        _isLoading = false;
      });
      return;
    }

    try {
      final results = await Future.wait([
        _restaurantRepo.getRestaurantById(_restaurantId!),
        _menuRepo.getRestaurantCategories(_restaurantId!),
        _menuRepo.getRestaurantMenuItems(_restaurantId!),
      ]);

      if (!mounted) return;
      setState(() {
        _restaurant = results[0] as Restaurant?;
        _categories = results[1] as List<MenuCategory>;
        _allMenuItems = results[2] as List<MenuItem>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load restaurant data';
        _isLoading = false;
      });
    }
  }

  List<MenuItem> get _filteredItems {
    if (_selectedCategoryIndex == 0) return _allMenuItems;
    if (_selectedCategoryIndex - 1 < _categories.length) {
      final categoryId = _categories[_selectedCategoryIndex - 1].id;
      return _allMenuItems.where((item) => item.categoryId == categoryId).toList();
    }
    return _allMenuItems;
  }

  void _addToCart(MenuItem item) {
    final cart = context.read<CartProvider>();
    final cartItem = CartItem(
      id: item.id,
      name: item.name,
      image: item.imageUrl ?? '',
      options: '',
      price: item.price,
      quantity: 1,
    );
    cart.addItem(
      cartItem,
      restaurantId: _restaurantId,
      restaurantName: _restaurant?.restaurantName,
    );

    setState(() => _animatingItems.add(item.id));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _animatingItems.remove(item.id));
    });
  }

  bool _isItemAnimating(String id) => _animatingItems.contains(id);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        body: SafeArea(
          child: Column(
            children: [
              _buildLoadingHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: List.generate(5, (_) => SkeletonLayouts.cartItem()),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _restaurant == null) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Restaurant not found',
                style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _error = null;
                      });
                      _loadData();
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          Positioned.fill(child: Container(color: AppColors.porcelain)),
          SafeArea(
            child: Column(
              children: [
                _buildHero(),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.turfGreen,
                    onRefresh: _loadData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMerchantInfo(),
                          _buildCategoryTabs(),
                          _buildMenuSection(),
                          _buildReviewsSection(),
                          _buildInfoSection(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                  ),
                ),
              ],
            ),
          ),
          Consumer<CartProvider>(
            builder: (context, cart, _) {
              if (cart.isNotEmpty) return _buildBottomCartBar(cart);
              return const SizedBox.shrink();
            },
          ),
          _buildFloatingNav(),
        ],
      ),
    );
  }

  Widget _buildLoadingHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Loading...',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final imageUrl = _restaurant?.imageUrl;
    return SizedBox(
      height: 260,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null && imageUrl.isNotEmpty)
            CachedImage(imagePath: imageUrl, fit: BoxFit.cover)
          else
            Container(
              color: Colors.grey[300],
              child: const Icon(Icons.restaurant, size: 72, color: Colors.grey),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.1),
                  Colors.black.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCircleIcon(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        _buildCircleIcon(
                          icon: Icons.ios_share,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Share: ${_restaurant?.restaurantName ?? ''}',
                                  style: GoogleFonts.montserrat(),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _buildCircleIcon(
                          icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : AppColors.evergreen,
                          onTap: () => setState(() => _isFavorite = !_isFavorite),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIcon({
    required IconData icon,
    required VoidCallback onTap,
    Color color = AppColors.evergreen,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildMerchantInfo() {
    final r = _restaurant!;
    return Container(
      transform: Matrix4.translationValues(0, -16, 0),
      decoration: const BoxDecoration(
        color: AppColors.porcelain,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.restaurantName,
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 4),
          if (r.description != null)
            Text(
              r.description!,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                color: const Color(0xFF777777),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetaItem(
                icon: Icons.star,
                iconColor: AppColors.amberFlame,
                value: r.rating?.toStringAsFixed(1) ?? 'N/A',
                label: r.totalRatings != null ? '${r.totalRatings} reviews' : 'Rating',
              ),
              _buildMetaItem(
                icon: Icons.access_time,
                value: '25-35',
                label: 'Minutes',
              ),
              _buildMetaItem(
                icon: Icons.place,
                value: '---',
                label: 'Distance',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: r.isActive ? AppColors.turfGreen : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                r.isActive ? 'Open Now' : 'Closed',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: r.isActive ? AppColors.turfGreen : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem({
    required IconData icon,
    Color iconColor = AppColors.evergreen,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6),
            ],
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 11,
            color: const Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    final tabItems = <Map<String, String>>[
      {'key': 'all', 'label': 'All Menu'},
      ..._categories.map((c) => {'key': c.id, 'label': c.name}),
    ];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabItems.length,
        itemBuilder: (context, index) {
          final cat = tabItems[index];
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategoryIndex = index),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.turfGreen : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                ),
              ),
              child: Text(
                cat['label']!,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF666666),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuSection() {
    final items = _filteredItems;

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No menu items available',
            style: GoogleFonts.montserrat(fontSize: 14, color: Colors.grey),
          ),
        ),
      );
    }

    // Group items by category for "All Menu" view
    if (_selectedCategoryIndex == 0 && _categories.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _buildGroupedMenu(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) => _buildMenuItemCard(item)).toList(),
      ),
    );
  }

  List<Widget> _buildGroupedMenu() {
    final widgets = <Widget>[];
    for (final cat in _categories) {
      final catItems = _allMenuItems.where((i) => i.categoryId == cat.id).toList();
      if (catItems.isEmpty) continue;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cat.name,
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
              const SizedBox(height: 12),
              ...catItems.map((item) => _buildMenuItemCard(item)),
            ],
          ),
        ),
      );
    }
    // Items without a category
    final uncategorized = _allMenuItems.where((i) => i.categoryId == null).toList();
    if (uncategorized.isNotEmpty) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Other',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
              const SizedBox(height: 12),
              ...uncategorized.map((item) => _buildMenuItemCard(item)),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _buildMenuItemCard(MenuItem item) {
    final isAnimating = _isItemAnimating(item.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.foodDetail,
            arguments: {
              'menuItem': item,
              'restaurantId': _restaurantId,
              'restaurantName': _restaurant?.restaurantName,
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? CachedImage(imagePath: item.imageUrl!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.fastfood, color: Colors.grey),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (item.description != null)
                      Text(
                        item.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xFF777777),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₱${item.price.toStringAsFixed(0)}',
                          style: GoogleFonts.montserrat(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.turfGreen,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _addToCart(item),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.turfGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isAnimating ? Icons.check : Icons.add,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewsSection() {
    final r = _restaurant!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reviews & Ratings',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
              Text(
                'View All',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.turfGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10),
              ],
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.rating?.toStringAsFixed(1) ?? '---',
                      style: GoogleFonts.montserrat(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.evergreen,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        final filled = r.rating != null && index < r.rating!.round();
                        return Padding(
                          padding: const EdgeInsets.only(right: 2),
                          child: Icon(
                            Icons.star,
                            size: 16,
                            color: filled ? AppColors.amberFlame : const Color(0xFFE0E0E0),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${r.totalRatings ?? 0} reviews',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF777777),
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

  Widget _buildInfoSection() {
    final r = _restaurant!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Restaurant Information',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoItem(
            icon: Icons.place_outlined,
            label: 'Address',
            value: r.address,
          ),
          _buildInfoItem(
            icon: Icons.phone,
            label: 'Contact Number',
            value: r.phone,
          ),
          _buildInfoItem(
            icon: Icons.email_outlined,
            label: 'Email',
            value: r.email,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.turfGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.evergreen,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    color: const Color(0xFF777777),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCartBar(CartProvider cart) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 72,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          10 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.cart),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.evergreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Center(
                        child: Text(
                          '${cart.itemCount}',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.evergreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'View Cart',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  '₱${cart.subtotal.toStringAsFixed(0)}',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingNav() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                ),
                _buildNavItem(
                  icon: Icons.search,
                  label: 'Search',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.search),
                ),
                _buildNavItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Orders',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.orders),
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.evergreen),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.evergreen,
            ),
          ),
        ],
      ),
    );
  }
}
