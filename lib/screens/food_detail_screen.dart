import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../models/menu_item.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../widgets/cached_image.dart';

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({super.key});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  int quantity = 1;
  int selectedSizeIndex = 0;
  Set<int> selectedAddons = {};
  bool isFavorite = false;
  final TextEditingController _instructionsController = TextEditingController();

  MenuItem? _menuItem;
  String? _restaurantId;
  String? _restaurantName;
  bool _argsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      _argsLoaded = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _menuItem = args['menuItem'] as MenuItem?;
        _restaurantId = args['restaurantId'] as String?;
        _restaurantName = args['restaurantName'] as String?;
      }
    }
  }

  /// Build size options from customization_options if present,
  /// otherwise show no size picker.
  List<CustomizationOption> get _sizeOptions {
    if (_menuItem == null) return [];
    return _menuItem!.customizationOptions
        .where((opt) => opt.name.toLowerCase().contains('size'))
        .toList();
  }

  /// Build addon options from customization_options if present.
  List<CustomizationOption> get _addonOptions {
    if (_menuItem == null) return [];
    return _menuItem!.customizationOptions
        .where((opt) => !opt.name.toLowerCase().contains('size'))
        .toList();
  }

  double get addonsTotal {
    double total = 0;
    for (var index in selectedAddons) {
      final allAddons = _flatAddons;
      if (index < allAddons.length) {
        total += allAddons[index]['price'] as double;
      }
    }
    return total;
  }

  /// Flatten addon options to a simple list of {name, price}
  List<Map<String, dynamic>> get _flatAddons {
    final list = <Map<String, dynamic>>[];
    for (final opt in _addonOptions) {
      for (final name in opt.options) {
        list.add({
          'name': name,
          'price': opt.priceModifier ?? 0.0,
        });
      }
    }
    return list;
  }

  double get basePrice => _menuItem?.price ?? 0;

  double get totalPrice => (basePrice + addonsTotal) * quantity;

  String get _selectedOptionsText {
    final parts = <String>[];
    // Size selection
    if (_sizeOptions.isNotEmpty) {
      for (final opt in _sizeOptions) {
        if (selectedSizeIndex < opt.options.length) {
          parts.add(opt.options[selectedSizeIndex]);
        }
      }
    }
    // Addons
    final flatList = _flatAddons;
    for (var i in selectedAddons) {
      if (i < flatList.length) {
        parts.add(flatList[i]['name'] as String);
      }
    }
    return parts.join(' • ');
  }

  void _addToCart() {
    if (_menuItem == null) return;

    final cart = context.read<CartProvider>();
    final cartItem = CartItem(
      id: _menuItem!.id,
      name: _menuItem!.name,
      image: _menuItem!.imageUrl ?? '',
      options: _selectedOptionsText,
      price: basePrice + addonsTotal,
      quantity: quantity,
    );

    cart.addItem(
      cartItem,
      restaurantId: _restaurantId,
      restaurantName: _restaurantName,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added ${quantity}x ${_menuItem!.name} to cart!',
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: AppColors.turfGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_menuItem == null) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'Item not found',
                style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final item = _menuItem!;
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildImageSection(item),
                _buildContentSection(item),
                const SizedBox(height: 100),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageSection(MenuItem item) {
    return Stack(
      children: [
        SizedBox(
          height: 300,
          width: double.infinity,
          child: item.imageUrl != null && item.imageUrl!.isNotEmpty
              ? CachedImage(imagePath: item.imageUrl!, fit: BoxFit.cover)
              : Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.fastfood, size: 80, color: Colors.grey),
                ),
        ),
        Container(
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.3),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.3),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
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
                    ),
                    child: const Icon(Icons.arrow_back, color: AppColors.evergreen),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => isFavorite = !isFavorite),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : AppColors.evergreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentSection(MenuItem item) {
    return Container(
      transform: Matrix4.translationValues(0, -20, 0),
      decoration: const BoxDecoration(
        color: AppColors.porcelain,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(item),
            const SizedBox(height: 20),
            if (item.description != null) ...[
              _buildDescription(item),
              const SizedBox(height: 24),
            ],
            if (_sizeOptions.isNotEmpty) ...[
              _buildSizeOptions(),
              const SizedBox(height: 24),
            ],
            if (_flatAddons.isNotEmpty) ...[
              _buildAddons(),
              const SizedBox(height: 24),
            ],
            _buildInstructions(),
            const SizedBox(height: 24),
            if (item.calories != null) ...[
              _buildNutrition(item),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(MenuItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (item.preparationTime != null) ...[
              const Icon(Icons.access_time, size: 16, color: Color(0xFF999999)),
              const SizedBox(width: 4),
              Text(
                '${item.preparationTime} min',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: const Color(0xFF999999),
                ),
              ),
              const SizedBox(width: 12),
            ],
            if (item.spiceLevel != null) ...[
              const Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
              const SizedBox(width: 4),
              Text(
                item.spiceLevel!,
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  color: const Color(0xFF999999),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '₱${item.price.toStringAsFixed(0)}',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.turfGreen,
          ),
        ),
        if (item.dietaryTags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: item.dietaryTags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tag,
                  style: GoogleFonts.montserrat(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.turfGreen,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildDescription(MenuItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.description!,
          style: GoogleFonts.montserrat(
            fontSize: 14,
            color: const Color(0xFF666666),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildSizeOptions() {
    // For now, use the first size customization option
    final sizeOpt = _sizeOptions.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sizeOpt.name,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: sizeOpt.options.asMap().entries.map((entry) {
            final index = entry.key;
            final label = entry.value;
            final isSelected = selectedSizeIndex == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedSizeIndex = index),
                child: Container(
                  margin: EdgeInsets.only(right: index < sizeOpt.options.length - 1 ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.turfGreen : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.evergreen,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAddons() {
    final flatList = _flatAddons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add-ons',
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 12),
        ...flatList.asMap().entries.map((entry) {
          final index = entry.key;
          final addon = entry.value;
          final isSelected = selectedAddons.contains(index);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  selectedAddons.remove(index);
                } else {
                  selectedAddons.add(index);
                }
              });
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          addon['name'] as String,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.evergreen,
                          ),
                        ),
                        if ((addon['price'] as double) > 0)
                          Text(
                            '+₱${(addon['price'] as double).toStringAsFixed(0)}',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: AppColors.turfGreen,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.turfGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? AppColors.turfGreen : const Color(0xFFCCCCCC),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInstructions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Special Instructions',
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _instructionsController,
          maxLines: 3,
          style: GoogleFonts.montserrat(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Any special requests? (e.g., extra spicy, no onions, well done...)',
            hintStyle: GoogleFonts.montserrat(color: const Color(0xFF999999), fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.turfGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNutrition(MenuItem item) {
    final nutrition = <Map<String, String>>[];
    if (item.calories != null) {
      nutrition.add({'value': '${item.calories}', 'label': 'Calories'});
    }

    if (nutrition.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nutritional Information',
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.evergreen,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: nutrition.map((n) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      n['value']!,
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.turfGreen,
                      ),
                    ),
                    Text(
                      n['label']!,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        color: const Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.porcelain,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (quantity > 1) setState(() => quantity--);
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      child: Text(
                        '-',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.evergreen,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Text(
                      '$quantity',
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.evergreen,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => quantity++),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      child: Text(
                        '+',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.evergreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _addToCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '₱${totalPrice.toStringAsFixed(0)}',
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
          ],
        ),
      ),
    );
  }
}
