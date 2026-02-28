import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../models/restaurant.dart';
import '../repositories/menu_repository.dart';
import '../repositories/restaurant_repository.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MenuRepository _menuRepo = MenuRepository();
  final RestaurantRepository _restaurantRepo = RestaurantRepository();

  String selectedFilter = 'all';
  List<String> recentSearches = [];
  bool isSearching = false;
  bool _isLoading = false;

  // Search results
  List<RecommendedItem> _menuResults = [];
  List<Restaurant> _restaurantResults = [];

  Timer? _debounce;

  final List<Map<String, String>> popularSearches = [
    {'icon': '🍕', 'name': 'Pizza'},
    {'icon': '🍔', 'name': 'Burger'},
    {'icon': '🍣', 'name': 'Sushi'},
    {'icon': '🍝', 'name': 'Pasta'},
    {'icon': '🍗', 'name': 'Chicken'},
    {'icon': '🍚', 'name': 'Rice'},
  ];

  final List<String> filters = ['All', 'Food', 'Restaurants'];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.isEmpty) {
      setState(() {
        isSearching = false;
        _menuResults = [];
        _restaurantResults = [];
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    setState(() {
      isSearching = true;
      _isLoading = true;
    });

    try {
      final futures = await Future.wait([
        (selectedFilter == 'restaurants')
            ? Future.value(<RecommendedItem>[])
            : _menuRepo.globalSearchMenuItems(query),
        (selectedFilter == 'food')
            ? Future.value(<Restaurant>[])
            : _restaurantRepo.searchRestaurants(query),
      ]);

      if (mounted) {
        setState(() {
          _menuResults = futures[0] as List<RecommendedItem>;
          _restaurantResults = futures[1] as List<Restaurant>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void searchFor(String query) {
    _searchController.text = query;
    if (!recentSearches.contains(query)) {
      setState(() {
        recentSearches.insert(0, query);
        if (recentSearches.length > 5) recentSearches.removeLast();
      });
    }
    _performSearch(query);
  }

  void removeRecent(String query) {
    setState(() {
      recentSearches.remove(query);
    });
  }

  int get _totalResults => _menuResults.length + _restaurantResults.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(),
            _buildFilterTabs(),
            Expanded(
              child: isSearching ? _buildSearchResults() : _buildDefaultContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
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
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                style: GoogleFonts.montserrat(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search for food or restaurants...',
                  hintStyle: GoogleFonts.montserrat(color: const Color(0xFF999999)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF999999)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          child: const Icon(Icons.close, color: Color(0xFF999999)),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter.toLowerCase();
          return GestureDetector(
            onTap: () {
              setState(() => selectedFilter = filter.toLowerCase());
              if (_searchController.text.isNotEmpty) {
                _performSearch(_searchController.text);
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.turfGreen : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                filter,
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

  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPopularSearches(),
          const SizedBox(height: 24),
          if (recentSearches.isNotEmpty) _buildRecentSearches(),
        ],
      ),
    );
  }

  Widget _buildPopularSearches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular Searches',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: popularSearches.length,
          itemBuilder: (context, index) {
            final item = popularSearches[index];
            return GestureDetector(
              onTap: () => searchFor(item['name']!),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(item['icon']!, style: const TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text(
                      item['name']!,
                      style: GoogleFonts.montserrat(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.evergreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentSearches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Searches',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 12),
        ...recentSearches.map((search) => GestureDetector(
              onTap: () => searchFor(search),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.history, color: Color(0xFF999999), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        search,
                        style: GoogleFonts.montserrat(fontSize: 14, color: AppColors.evergreen),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => removeRecent(search),
                      child: const Icon(Icons.close, color: Color(0xFF999999), size: 18),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.turfGreen),
      );
    }

    if (_totalResults == 0) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Found $_totalResults results',
                style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // Restaurant results
              if (_restaurantResults.isNotEmpty && selectedFilter != 'food') ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Restaurants',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                ),
                ..._restaurantResults.map((r) => _buildRestaurantCard(r)),
                const SizedBox(height: 16),
              ],
              // Menu item results
              if (_menuResults.isNotEmpty && selectedFilter != 'restaurants') ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Menu Items',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                ),
                ..._menuResults.map((r) => _buildMenuItemCard(r)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantCard(Restaurant restaurant) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.merchantDetail,
          arguments: {'restaurantId': restaurant.id},
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: restaurant.imageUrl != null && restaurant.imageUrl!.isNotEmpty
                  ? Image.network(
                      restaurant.imageUrl!,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(70, Icons.restaurant),
                    )
                  : _buildPlaceholder(70, Icons.restaurant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.restaurantName,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (restaurant.description != null)
                    Text(
                      restaurant.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF999999)),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.amberFlame),
                      const SizedBox(width: 4),
                      Text(
                        (restaurant.rating ?? 0).toStringAsFixed(1),
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.evergreen,
                        ),
                      ),
                      if (restaurant.address.isNotEmpty) ...[
                        Text(' • ', style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF999999))),
                        Expanded(
                          child: Text(
                            restaurant.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.montserrat(fontSize: 11, color: const Color(0xFF999999)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItemCard(RecommendedItem rec) {
    final item = rec.menuItem;
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.foodDetail,
          arguments: {
            'menuItem': item,
            'restaurantId': item.restaurantId,
            'restaurantName': rec.restaurantName,
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? Image.network(
                      item.imageUrl!,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(70, Icons.fastfood),
                    )
                  : _buildPlaceholder(70, Icons.fastfood),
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
                  Text(
                    rec.restaurantName,
                    style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF999999)),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (rec.restaurantRating != null) ...[
                        const Icon(Icons.star, size: 14, color: AppColors.amberFlame),
                        const SizedBox(width: 4),
                        Text(
                          rec.restaurantRating!.toStringAsFixed(1),
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.evergreen,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        '₱${item.price.toStringAsFixed(0)}',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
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
      ),
    );
  }

  Widget _buildPlaceholder(double size, IconData icon) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.grey),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off, size: 40, color: AppColors.turfGreen),
          ),
          const SizedBox(height: 20),
          Text(
            'No Results Found',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We couldn\'t find what you\'re looking for.\nTry searching with different keywords.',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
          ),
        ],
      ),
    );
  }
}
