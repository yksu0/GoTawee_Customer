import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedFilter = 'all';
  List<String> recentSearches = ['Chicken Adobo', 'Burger Palace', 'Pancit Canton'];
  bool isSearching = false;
  List<Map<String, dynamic>> searchResults = [];

  final List<Map<String, String>> popularSearches = [
    {'icon': '🍕', 'name': 'Pizza'},
    {'icon': '🍔', 'name': 'Burger'},
    {'icon': '🍣', 'name': 'Sushi'},
    {'icon': '🍝', 'name': 'Pasta'},
    {'icon': '🍗', 'name': 'Chicken'},
    {'icon': '🍚', 'name': 'Rice'},
  ];

  final List<String> filters = ['All', 'Food', 'Restaurants', 'Rice', 'Noodles', 'Fried', 'Seafood'];

  final List<Map<String, dynamic>> allItems = [
    {'name': 'Chicken Adobo Rice', 'type': 'food', 'category': 'rice', 'price': 199, 'rating': 4.8, 'image': 'assets/assets/training/Rice/1.jpg'},
    {'name': 'Beef Tapa Rice', 'type': 'food', 'category': 'rice', 'price': 249, 'rating': 4.7, 'image': 'assets/assets/training/Rice/5.jpg'},
    {'name': 'Pancit Canton', 'type': 'food', 'category': 'noodles', 'price': 145, 'rating': 4.5, 'image': 'assets/assets/training/Noodles-Pasta/25.jpg'},
    {'name': 'Fried Chicken', 'type': 'food', 'category': 'fried', 'price': 189, 'rating': 4.6, 'image': 'assets/assets/training/Fried food/15.jpg'},
    {'name': 'Golden Spoon Restaurant', 'type': 'restaurants', 'cuisine': 'Filipino', 'rating': 4.8, 'image': 'assets/assets/training/Rice/0.jpg'},
    {'name': 'Burger Palace', 'type': 'restaurants', 'cuisine': 'American', 'rating': 4.6, 'image': 'assets/assets/training/Fried food/78.jpg'},
    {'name': 'Pasta Paradise', 'type': 'restaurants', 'cuisine': 'Italian', 'rating': 4.7, 'image': 'assets/assets/training/Noodles-Pasta/88.jpg'},
    {'name': 'Grilled Salmon', 'type': 'food', 'category': 'seafood', 'price': 399, 'rating': 4.9, 'image': 'assets/assets/training/Meat/89.jpg'},
  ];

  void performSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        isSearching = false;
        searchResults = [];
      });
      return;
    }

    setState(() {
      isSearching = true;
      searchResults = allItems.where((item) {
        final matchesQuery = item['name'].toString().toLowerCase().contains(query.toLowerCase());
        final matchesFilter = selectedFilter == 'all' ||
            item['type'] == selectedFilter ||
            item['category'] == selectedFilter;
        return matchesQuery && matchesFilter;
      }).toList();
    });
  }

  void searchFor(String query) {
    _searchController.text = query;
    if (!recentSearches.contains(query)) {
      setState(() {
        recentSearches.insert(0, query);
        if (recentSearches.length > 5) recentSearches.removeLast();
      });
    }
    performSearch(query);
  }

  void removeRecent(String query) {
    setState(() {
      recentSearches.remove(query);
    });
  }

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
                onChanged: performSearch,
                style: GoogleFonts.montserrat(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search for food or restaurants...',
                  hintStyle: GoogleFonts.montserrat(color: const Color(0xFF999999)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF999999)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            performSearch('');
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
              performSearch(_searchController.text);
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
    if (searchResults.isEmpty) {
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
                'Found ${searchResults.length} results',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: const Color(0xFF666666),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    const Icon(Icons.sort, size: 18, color: AppColors.turfGreen),
                    const SizedBox(width: 4),
                    Text(
                      'Sort',
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.turfGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final item = searchResults[index];
              return _buildResultCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(Map<String, dynamic> item) {
    final isRestaurant = item['type'] == 'restaurants';
    return GestureDetector(
      onTap: () {
        if (isRestaurant) {
          Navigator.pushNamed(context, '/merchant-detail');
        } else {
          Navigator.pushNamed(context, '/food-detail');
        }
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
              child: Image.asset(
                item['image'],
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 70,
                  height: 70,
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
                    item['name'],
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isRestaurant ? item['cuisine'] : item['category'].toString().toUpperCase(),
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: const Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: AppColors.amberFlame),
                      const SizedBox(width: 4),
                      Text(
                        '${item['rating']}',
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.evergreen,
                        ),
                      ),
                      if (!isRestaurant) ...[
                        const Spacer(),
                        Text(
                          '₱${item['price']}',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.turfGreen,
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
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: const Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
}
