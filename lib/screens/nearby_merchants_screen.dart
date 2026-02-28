import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class NearbyMerchantsScreen extends StatefulWidget {
  const NearbyMerchantsScreen({super.key});

  @override
  State<NearbyMerchantsScreen> createState() => _NearbyMerchantsScreenState();
}

class _NearbyMerchantsScreenState extends State<NearbyMerchantsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  final int _cartCount = 0; // static for now

  final List<Map<String, dynamic>> _merchants = const [
    {
      'id': 1,
      'name': 'Golden Spoon Restaurant',
      'rating': 4.8,
      'distance': '1.2 km',
      'details': 'Asian Cuisine • 25-35 min',
      'points': 250,
      'logo': 'assets/assets/training/Rice/0.jpg',
      'previews': [
        'assets/assets/training/Rice/1.jpg',
        'assets/assets/training/Rice/2.jpg',
        'assets/assets/training/Rice/3.jpg',
      ],
      'tags': ['all', 'lunch', 'dinner'],
    },
    {
      'id': 2,
      'name': 'Sweet Treats Bakery',
      'rating': 4.9,
      'distance': '0.8 km',
      'details': 'Bakery & Desserts • 15-25 min',
      'points': 180,
      'logo': 'assets/assets/training/Dessert/0.jpg',
      'previews': [
        'assets/assets/training/Dessert/1.jpg',
        'assets/assets/training/Dessert/2.jpg',
        'assets/assets/training/Dessert/3.jpg',
      ],
      'tags': ['all', 'breakfast', 'dessert'],
    },
    {
      'id': 3,
      'name': 'Noodle House',
      'rating': 4.7,
      'distance': '1.5 km',
      'details': 'Noodles & Pasta • 20-30 min',
      'points': 320,
      'logo': 'assets/assets/training/Noodles-Pasta/0.jpg',
      'previews': [
        'assets/assets/training/Noodles-Pasta/1.jpg',
        'assets/assets/training/Noodles-Pasta/2.jpg',
        'assets/assets/training/Noodles-Pasta/3.jpg',
      ],
      'tags': ['all', 'lunch', 'dinner'],
    },
  ];

  List<Map<String, dynamic>> get _filteredMerchants {
    final query = _searchController.text.toLowerCase();
    return _merchants.where((m) {
      final matchesFilter = _selectedFilter == 'all' ||
          (m['tags'] as List).contains(_selectedFilter);
      final text = '${(m['name'] as String).toLowerCase()} ${(m['details'] as String).toLowerCase()}';
      final matchesSearch = query.isEmpty || text.contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildSearchSection(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: _filteredMerchants.length,
                    itemBuilder: (context, index) {
                      final merchant = _filteredMerchants[index];
                      return _buildMerchantCard(merchant);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(200),
            ),
          ),
        ),
        Positioned(
          top: 60,
          left: -40,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.amberFlame.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(200),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Nearby Merchants',
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.evergreen,
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/cart');
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.shopping_bag_outlined,
                          color: AppColors.evergreen, size: 20),
                    ),
                    if (_cartCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$_cartCount',
                            style: GoogleFonts.montserrat(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/profile');
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person_outline,
                      color: AppColors.evergreen, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(Icons.search, color: Color(0xFF999999), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.montserrat(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search for restaurants...',
                      hintStyle: GoogleFonts.montserrat(
                        fontSize: 13,
                        color: const Color(0xFF999999),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('All Locations', 'all'),
                _buildFilterChip('Breakfast', 'breakfast'),
                _buildFilterChip('Lunch', 'lunch'),
                _buildFilterChip('Dinner', 'dinner'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final bool isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = key;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.turfGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF666666),
          ),
        ),
      ),
    );
  }

  Widget _buildMerchantCard(Map<String, dynamic> merchant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  merchant['logo'] as String,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 56,
                    height: 56,
                    color: Colors.grey[200],
                    child: const Icon(Icons.restaurant, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      merchant['name'] as String,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.star,
                            size: 12, color: AppColors.amberFlame),
                        const SizedBox(width: 3),
                        Text(
                          (merchant['rating'] as double).toStringAsFixed(1),
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.evergreen,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text('•',
                            style: GoogleFonts.montserrat(
                                fontSize: 11,
                                color: const Color(0xFF999999))),
                        const SizedBox(width: 4),
                        Text(
                          merchant['distance'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: 11,
                            color: const Color(0xFF999999),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      merchant['details'] as String,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: const Color(0xFF777777),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.porcelain,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Icon(Icons.emoji_events_outlined,
                        size: 18, color: AppColors.evergreen),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${merchant['points']} pts',
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      color: const Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: Row(
              children: (merchant['previews'] as List<String>).map((path) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        path,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.fastfood,
                              color: Colors.grey, size: 18),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/merchant-detail');
              },
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                side: const BorderSide(color: AppColors.evergreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.arrow_forward,
                  size: 16, color: AppColors.evergreen),
              label: Text(
                'See More',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.evergreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
