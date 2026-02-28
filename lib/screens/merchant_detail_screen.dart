import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class MerchantDetailScreen extends StatefulWidget {
  const MerchantDetailScreen({super.key});

  @override
  State<MerchantDetailScreen> createState() => _MerchantDetailScreenState();
}

class _MerchantDetailScreenState extends State<MerchantDetailScreen> {
  bool _isFavorite = false;
  int _cartCount = 0;
  double _cartTotal = 0;
  int _selectedCategoryIndex = 0; // 0: All, 1: Popular, 2: Rice, 3: Noodles, 4: Seafood, 5: Desserts
  final Set<String> _animatingItems = {};

  final List<Map<String, String>> _categories = const [
    {'key': 'all', 'label': 'All Menu'},
    {'key': 'popular', 'label': 'Popular'},
    {'key': 'rice', 'label': 'Rice Dishes'},
    {'key': 'noodles', 'label': 'Noodles'},
    {'key': 'seafood', 'label': 'Seafood'},
    {'key': 'desserts', 'label': 'Desserts'},
  ];

  final List<Map<String, dynamic>> _popularItems = const [
    {
      'name': 'Chicken Adobo Rice',
      'description': 'Savory Filipino chicken adobo served with garlic rice and vegetables',
      'price': 249,
      'image': 'assets/assets/training/Rice/1.jpg',
      'category': 'rice',
    },
    {
      'name': 'Beef Tapa Rice',
      'description': 'Marinated beef tapa with fried egg, garlic rice, and tomatoes',
      'price': 299,
      'image': 'assets/assets/training/Rice/5.jpg',
      'category': 'rice',
    },
    {
      'name': 'Grilled Bangus',
      'description': 'Filipino milkfish grilled to perfection with special sauce',
      'price': 349,
      'image': 'assets/assets/training/Seafood/12.jpg',
      'category': 'seafood',
    },
  ];

  final List<Map<String, dynamic>> _riceDishes = const [
    {
      'name': 'Pork Sisig Rice',
      'description': 'Sizzling sisig served with steamed rice and egg on top',
      'price': 279,
      'image': 'assets/assets/training/Rice/8.jpg',
      'category': 'rice',
    },
    {
      'name': 'Fried Chicken Rice',
      'description': 'Crispy fried chicken with java rice and gravy',
      'price': 229,
      'image': 'assets/assets/training/Rice/15.jpg',
      'category': 'rice',
    },
  ];

  final List<Map<String, dynamic>> _noodles = const [
    {
      'name': 'Pancit Canton',
      'description': 'Filipino stir-fried noodles with vegetables and meat',
      'price': 199,
      'image': 'assets/assets/training/Noodles-Pasta/8.jpg',
      'category': 'noodles',
    },
  ];

  void _addToCart(String name, int price) {
    setState(() {
      _cartCount += 1;
      _cartTotal += price;
      _animatingItems.add(name);
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() {
        _animatingItems.remove(name);
      });
    });
  }

  bool _isItemAnimating(String name) => _animatingItems.contains(name);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          Positioned.fill(child: _buildBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHero(),
                Expanded(
                  child: SingleChildScrollView(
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
              ],
            ),
          ),
          if (_cartCount > 0) _buildBottomCartBar(),
          _buildFloatingNav(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(color: AppColors.porcelain);
  }

  Widget _buildHero() {
    return SizedBox(
      height: 260,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/assets/training/Rice/0.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.restaurant, size: 72, color: Colors.grey),
            ),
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
                                  'Share: Golden Spoon Restaurant',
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
            'Golden Spoon Restaurant',
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Asian Cuisine • Rice Dishes • Filipino',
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
                value: '4.8',
                label: 'Rating',
              ),
              _buildMetaItem(
                icon: Icons.access_time,
                value: '25-35',
                label: 'Minutes',
              ),
              _buildMetaItem(
                icon: Icons.place,
                value: '1.2 km',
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
                decoration: const BoxDecoration(
                  color: AppColors.turfGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Open Now',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.turfGreen,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• Closes at 10:00 PM',
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  color: const Color(0xFF777777),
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
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = index;
              });
            },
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedCategoryIndex == 0 || _selectedCategoryIndex == 1)
            _buildMenuCategory('Popular Items', _popularItems),
          if (_selectedCategoryIndex == 0 || _selectedCategoryIndex == 2)
            _buildMenuCategory('Rice Dishes', _riceDishes),
          if (_selectedCategoryIndex == 0 || _selectedCategoryIndex == 3)
            _buildMenuCategory('Noodles', _noodles),
        ],
      ),
    );
  }

  Widget _buildMenuCategory(String title, List<Map<String, dynamic>> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: items
                .map((item) => _buildMenuItemCard(
                      name: item['name'] as String,
                      description: item['description'] as String,
                      price: item['price'] as int,
                      imagePath: item['image'] as String,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard({
    required String name,
    required String description,
    required int price,
    required String imagePath,
  }) {
    final isAnimating = _isItemAnimating(name);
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
          Navigator.pushNamed(context, '/food-detail');
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imagePath,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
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
                      name,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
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
                          '₱$price',
                          style: GoogleFonts.montserrat(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.turfGreen,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _addToCart(name, price);
                          },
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
                      '4.8',
                      style: GoogleFonts.montserrat(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.evergreen,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        final isFilled = index < 4;
                        return Padding(
                          padding: const EdgeInsets.only(right: 2),
                          child: Icon(
                            Icons.star,
                            size: 16,
                            color: isFilled ? AppColors.amberFlame : const Color(0xFFE0E0E0),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '245 reviews',
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xFF777777),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _buildRatingBarRow(5, 75, 184),
                      _buildRatingBarRow(4, 15, 37),
                      _buildRatingBarRow(3, 6, 15),
                      _buildRatingBarRow(2, 3, 7),
                      _buildRatingBarRow(1, 1, 2),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildReviewCard(
            initials: 'JD',
            name: 'Juan Dela Cruz',
            rating: '5.0',
            text:
                'Amazing food! The Chicken Adobo Rice was absolutely delicious. Great portion sizes and very affordable. Will definitely order again!',
            date: '2 days ago',
          ),
          _buildReviewCard(
            initials: 'MS',
            name: 'Maria Santos',
            rating: '4.5',
            text:
                'Fast delivery and food arrived hot. The beef tapa was tender and flavorful. My new favorite restaurant!',
            date: '1 week ago',
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBarRow(int star, double percent, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$star',
            style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF777777)),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(999),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: percent / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF777777)),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard({
    required String initials,
    required String name,
    required String rating,
    required String text,
    required String date,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.turfGreen.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.evergreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    name,
                    style: GoogleFonts.montserrat(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.evergreen,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.star, size: 14, color: AppColors.amberFlame),
                  const SizedBox(width: 4),
                  Text(
                    rating,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: const Color(0xFF555555),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            date,
            style: GoogleFonts.montserrat(
              fontSize: 11,
              color: const Color(0xFF999999),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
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
            icon: Icons.access_time,
            label: 'Opening Hours',
            value: 'Monday - Sunday\n10:00 AM - 10:00 PM',
          ),
          _buildInfoItem(
            icon: Icons.place_outlined,
            label: 'Address',
            value: '123 Main Street, Downtown\nMetro Manila, Philippines',
          ),
          _buildInfoItem(
            icon: Icons.phone,
            label: 'Contact Number',
            value: '+63 912 345 6789',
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

  Widget _buildBottomCartBar() {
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
          onTap: () {
            Navigator.pushNamed(context, '/cart');
          },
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
                          '$_cartCount',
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
                  '₱${_cartTotal.toStringAsFixed(0)}',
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
                    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                  },
                ),
                _buildNavItem(
                  icon: Icons.search,
                  label: 'Search',
                  onTap: () {
                    Navigator.pushNamed(context, '/search');
                  },
                ),
                _buildNavItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Orders',
                  onTap: () {
                    Navigator.pushNamed(context, '/orders');
                  },
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  onTap: () {
                    Navigator.pushNamed(context, '/profile');
                  },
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
