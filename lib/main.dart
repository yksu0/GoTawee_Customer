import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'constants/app_colors.dart';
import 'constants/app_routes.dart';
import 'providers/cart_provider.dart';
import 'providers/user_provider.dart';
import 'providers/favorites_provider.dart';
import 'repositories/menu_repository.dart';
import 'repositories/restaurant_repository.dart';
import 'models/restaurant.dart';
import 'widgets/cached_image.dart';
import 'widgets/skeleton_loader.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/search_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/order_tracking_screen.dart';
import 'screens/food_detail_screen.dart';
import 'screens/merchant_detail_screen.dart';
import 'screens/nearby_merchants_screen.dart';
import 'screens/ride_booking_screen.dart';
import 'screens/ride_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");
  
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: const GotaweeApp(),
    ),
  );
}

class GotaweeApp extends StatelessWidget {
  const GotaweeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Go Tawi - Food Delivery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.turfGreen),
        textTheme: GoogleFonts.montserratTextTheme(),
        scaffoldBackgroundColor: AppColors.porcelain,
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
        AppRoutes.confirmation: (context) => const ConfirmationScreen(),
        AppRoutes.home: (context) => const HomePage(),
        AppRoutes.cart: (context) => const CartScreen(),
        AppRoutes.search: (context) => const SearchScreen(),
        AppRoutes.orders: (context) => const OrdersScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.orderTracking: (context) => const OrderTrackingScreen(),
        AppRoutes.foodDetail: (context) => const FoodDetailScreen(),
        AppRoutes.merchantDetail: (context) => const MerchantDetailScreen(),
        AppRoutes.nearbyMerchants: (context) => const NearbyMerchantsScreen(),
        AppRoutes.rideBooking: (context) => const RideBookingScreen(),
        AppRoutes.rideHome: (context) => const RideHomeScreen(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _selectedNavIndex = 0;
  int _selectedCategoryIndex = -1; // -1 = All
  String? _selectedCategoryName; // null = All
  int _selectedServiceIndex = 0; // 0=Food Delivery, 1=Ride Hailing

  @override
  void initState() {
    super.initState();
  }


  void _onNavItemSelected(int index) {
    setState(() {
      _selectedNavIndex = index;
    });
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

  Widget _buildCurrentTab() {
    switch (_selectedNavIndex) {
      case 0:
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: 100 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(onCartTap: () {
                Navigator.pushNamed(context, '/cart');
              }),
              _ServiceToggle(
                selectedIndex: _selectedServiceIndex,
                onChanged: (index) {
                  setState(() => _selectedServiceIndex = index);
                  if (index == 1) {
                    Navigator.pushReplacementNamed(context, AppRoutes.rideHome);
                  }
                },
              ),
              const _SearchSection(),
              _DealsSection(onDealTap: (code) => _showToast('pied code: $code')),
              _CategoriesSection(
                selectedIndex: _selectedCategoryIndex,
                onCategorySelected: _onCategorySelected,
              ),
              _RecommendedSection(
                categoryName: _selectedCategoryName,
                onAddToCart: _onAddToCart,
              ),
              const _NearYouSection(),
              const _SpecialOfferSection(),
            ],
          ),
        );
      case 1:
        return const SearchScreen();
      case 2:
        return const OrdersScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.montserrat(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        backgroundColor: AppColors.evergreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        margin: EdgeInsets.only(
          bottom: 100 + MediaQuery.of(context).padding.bottom,
          left: 40,
          right: 40,
        ),
        duration: const Duration(milliseconds: 2500),
      ),
    );
  }

  void _onCategorySelected(int index) {
    final categories = ['Pizza', 'Burgers', 'Asian', 'Mexican', 'Fast'];
    setState(() {
      if (_selectedCategoryIndex == index) {
        // Deselect → show All
        _selectedCategoryIndex = -1;
        _selectedCategoryName = null;
      } else {
        _selectedCategoryIndex = index;
        _selectedCategoryName = categories[index];
      }
    });
  }

  void _onAddToCart(String foodName) {
    _showToast('Added $foodName to cart');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackgroundShapes(),
          // Main content
          SafeArea(
            child: _buildCurrentTab(),
          ),
          // Floating Navigation
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
            child: _FloatingNav(
              selectedIndex: _selectedNavIndex,
              onItemSelected: _onNavItemSelected,
            ),
          ),
        ],
      ),
    );
  }
}

// Background accent with zigzag shape (animated morph)
class _BackgroundAccent extends StatefulWidget {
  const _BackgroundAccent();

  @override
  State<_BackgroundAccent> createState() => _BackgroundAccentState();
}

class _BackgroundAccentState extends State<_BackgroundAccent> with SingleTickerProviderStateMixin {
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.28,
      width: double.infinity,
      child: Stack(
        children: [
          // Yellow shadow layer
          Positioned(
            top: 3,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              child: ClipPath(
                clipper: _ZigzagClipper(),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Main green gradient layer
          ClipPath(
            clipper: _ZigzagClipper(),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.28,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1a5f42),
                    Color(0xFF144630),
                    Color(0xFF164238),
                    Color(0xFF183526),
                  ],
                  stops: [0.0, 0.25, 0.6, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  // Floating circle decoration (animated)
                  AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      return Positioned(
                        top: 60 + (_floatController.value * 10 - 5),
                        right: 40,
                        child: Transform.rotate(
                          angle: _floatController.value * 2 * 3.14159,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFB6A570).withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Floating blob decoration (animated)
                  AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      return Positioned(
                        top: 30 + ((1 - _floatController.value) * 10 - 5),
                        left: 60,
                        child: Transform.rotate(
                          angle: -_floatController.value * 2 * 3.14159,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              color: const Color(0xFFC7931B).withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom clipper for zigzag shape with morph states
class _ZigzagClipper extends CustomClipper<Path> {
  _ZigzagClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(size.width, 0);

    path.lineTo(size.width, size.height * 0.65);
    path.lineTo(size.width * 0.8, size.height * 0.8);
    path.lineTo(size.width * 0.6, size.height * 0.6);
    path.lineTo(size.width * 0.4, size.height * 0.75);
    path.lineTo(size.width * 0.2, size.height * 0.9);
    path.lineTo(0, size.height * 0.8);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _ZigzagClipper oldClipper) => false;
}

// Top Bar with location and action buttons
class _TopBar extends StatelessWidget {
  final VoidCallback? onCartTap;
  
  const _TopBar({this.onCartTap});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final address = user?.address ?? 'Set your address';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Delivery location
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.evergreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deliver to',
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: AppColors.evergreen.withValues(alpha: 0.7),
                    ),
                  ),
                  Text(
                    address,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Action buttons
          Row(
            children: [
              _ActionButton(
                icon: Icons.shopping_cart_outlined,
                badgeCount: context.watch<CartProvider>().itemCount,
                onTap: onCartTap ?? () {},
              ),
              const SizedBox(width: 12),
              _ActionButton(
                icon: Icons.person_outline,
                onTap: () {
                  Navigator.pushNamed(context, '/profile');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Action button widget (cart, profile)
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final int? badgeCount;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, color: AppColors.evergreen, size: 20),
            if (badgeCount != null)
              Positioned(
                top: -8,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: const BoxDecoration(
                    color: AppColors.amberFlame,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$badgeCount',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Service Toggle Tabs (Food Delivery / Ride Hailing)
class _ServiceToggle extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onChanged;

  const _ServiceToggle({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(0),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selectedIndex == 0 ? AppColors.turfGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.restaurant,
                        size: 18,
                        color: selectedIndex == 0 ? Colors.white : AppColors.evergreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Food Delivery',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selectedIndex == 0 ? Colors.white : AppColors.evergreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selectedIndex == 1 ? AppColors.turfGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.directions_car,
                        size: 18,
                        color: selectedIndex == 1 ? Colors.white : AppColors.evergreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ride Hailing',
                        style: GoogleFonts.montserrat(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selectedIndex == 1 ? Colors.white : AppColors.evergreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Search Section
class _SearchSection extends StatelessWidget {
  const _SearchSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 46),
      child: Row(
        children: [
          // Search box
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/search');
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Color(0xFF999999), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Search for food, restaurants...',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          color: const Color(0xFF999999),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Filter button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.turfGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.tune,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

// Deals & Promos Section
class _DealsSection extends StatelessWidget {
  final Function(String)? onDealTap;
  
  const _DealsSection({this.onDealTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Deals & Promos',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
              shadows: [
                Shadow(
                  color: Colors.white.withValues(alpha: 0.8),
                  blurRadius: 8,
                  offset: const Offset(0, 0),
                ),
                Shadow(
                  color: Colors.white,
                  blurRadius: 4,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _DealCard(
                title: '50% OFF',
                subtitle: 'First Order Special',
                code: 'WELCOME50',
                isFeatured: true,
                onTap: () => onDealTap?.call('WELCOME50'),
              ),
              const SizedBox(width: 16),
              _DealCard(
                title: 'Free Delivery',
                subtitle: 'Weekend Special',
                code: 'FREEDELIVERY',
                isFeatured: false,
                onTap: () => onDealTap?.call('FREEDELIVERY'),
              ),
              const SizedBox(width: 16),
              _DealCard(
                title: '20% OFF',
                subtitle: 'Student Discount',
                code: 'STUDENT20',
                isFeatured: false,
                onTap: () => onDealTap?.call('STUDENT20'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// Deal Card Widget with animation
class _DealCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String code;
  final bool isFeatured;
  final VoidCallback? onTap;

  const _DealCard({
    required this.title,
    required this.subtitle,
    required this.code,
    required this.isFeatured,
    this.onTap,
  });

  @override
  State<_DealCard> createState() => _DealCardState();
}

class _DealCardState extends State<_DealCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: 280,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: widget.isFeatured
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.amberFlame, AppColors.lightGold],
                      )
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.turfGreen, AppColors.evergreen],
                      ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: widget.isFeatured ? AppColors.evergreen : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: widget.isFeatured
                                ? AppColors.evergreen.withValues(alpha: 0.9)
                                : Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.code,
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: widget.isFeatured ? AppColors.evergreen : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Burger image
                  CachedImage(
                    imagePath: 'assets/assets/images/deals/delicious-juicy-double-cheeseburger-mid-air-levitation.png',
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                    borderRadius: 8,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Categories Section
class _CategoriesSection extends StatelessWidget {
  final int selectedIndex;
  final Function(int)? onCategorySelected;
  
  const _CategoriesSection({
    this.selectedIndex = -1,
    this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      (Icons.local_pizza_outlined, 'Pizza'),
      (Icons.lunch_dining_outlined, 'Burgers'),
      (Icons.ramen_dining_outlined, 'Asian'),
      (Icons.restaurant_outlined, 'Mexican'),
      (Icons.fastfood_outlined, 'Fast'),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Categories',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _CategoryItem(
                icon: categories[index].$1,
                name: categories[index].$2,
                isSelected: selectedIndex == index,
                onTap: () => onCategorySelected?.call(index),
              );
            },
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// Category Item Widget with animation
class _CategoryItem extends StatefulWidget {
  final IconData icon;
  final String name;
  final bool isSelected;
  final VoidCallback? onTap;

  const _CategoryItem({
    required this.icon,
    required this.name,
    this.isSelected = false,
    this.onTap,
  });

  @override
  State<_CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<_CategoryItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: widget.isSelected ? AppColors.turfGreen : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: widget.isSelected 
                            ? AppColors.turfGreen.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.1),
                        blurRadius: widget.isSelected ? 12 : 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.icon,
                    size: 28,
                    color: widget.isSelected ? Colors.white : AppColors.evergreen,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.name,
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: widget.isSelected ? AppColors.turfGreen : AppColors.evergreen,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Recommended Section — fetches featured items from Supabase
class _RecommendedSection extends StatefulWidget {
  final String? categoryName;
  final Function(String)? onAddToCart;

  const _RecommendedSection({
    this.categoryName,
    this.onAddToCart,
  });

  @override
  State<_RecommendedSection> createState() => _RecommendedSectionState();
}

class _RecommendedSectionState extends State<_RecommendedSection> {
  final MenuRepository _menuRepo = MenuRepository();
  List<RecommendedItem> _items = [];
  bool _isLoading = true;
  String? _error;
  String? _currentCategory;

  @override
  void initState() {
    super.initState();
    _currentCategory = widget.categoryName;
    _fetchRecommended();
  }

  @override
  void didUpdateWidget(covariant _RecommendedSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryName != widget.categoryName) {
      _currentCategory = widget.categoryName;
      _fetchRecommended();
    }
  }

  Future<void> _fetchRecommended() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await _menuRepo.getAllRecommendedItems(
        limit: 8,
        categoryName: _currentCategory,
      );
      if (mounted) {
        setState(() {
          _items = items;
          _isLoading = false;
        });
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Recommended',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_isLoading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.68,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              itemBuilder: (context, index) => _buildFoodSkeleton(),
            ),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'Could not load recommendations',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _fetchRecommended,
                    icon: const Icon(Icons.refresh, size: 16, color: AppColors.turfGreen),
                    label: Text('Retry', style: GoogleFonts.montserrat(color: AppColors.turfGreen, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          )
        else if (_items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                'No recommendations yet',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  color: AppColors.darkGrey,
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.68,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final mi = item.menuItem;
                final prepTime = mi.preparationTime != null
                    ? '${mi.preparationTime} min'
                    : '';
                final favProvider = context.watch<FavoritesProvider>();
                return _FoodCard(
                  name: mi.name,
                  restaurant: item.restaurantName,
                  rating: item.restaurantRating ?? 0.0,
                  deliveryTime: prepTime,
                  price: mi.price,
                  imagePath: mi.imageUrl ?? '',
                  isFavorite: favProvider.isItemFavorite(mi.id),
                  onFavoriteTap: () => favProvider.toggleItemFavorite(mi.id),
                  onAddToCart: () => widget.onAddToCart?.call(mi.name),
                  restaurantId: mi.restaurantId,
                  menuItemId: mi.id,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildFoodSkeleton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SkeletonLoader(
              width: double.infinity,
              height: 100,
              borderRadius: 12,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 100, height: 14, borderRadius: 4),
                const SizedBox(height: 6),
                SkeletonLoader(width: 70, height: 12, borderRadius: 4),
                const SizedBox(height: 8),
                SkeletonLoader(width: 60, height: 12, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Food Card Widget with animations
class _FoodCard extends StatefulWidget {
  final String name;
  final String restaurant;
  final double rating;
  final String deliveryTime;
  final double price;
  final String imagePath;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToCart;
  final String? restaurantId;
  final String? menuItemId;

  const _FoodCard({
    required this.name,
    required this.restaurant,
    required this.rating,
    required this.deliveryTime,
    required this.price,
    required this.imagePath,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onAddToCart,
    this.restaurantId,
    this.menuItemId,
  });

  @override
  State<_FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<_FoodCard> with SingleTickerProviderStateMixin {
  late AnimationController _addToCartController;
  late Animation<double> _addToCartAnimation;

  @override
  void initState() {
    super.initState();
    _addToCartController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _addToCartAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _addToCartController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _addToCartController.dispose();
    super.dispose();
  }

  void _onAddToCartTap() {
    _addToCartController.forward(from: 0);
    widget.onAddToCart?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/merchant-detail',
          arguments: {'restaurantId': widget.restaurantId},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Food image
            Stack(
              children: [
                Container(
                  height: 100,
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: CachedImage(
                    imagePath: widget.imagePath,
                    width: double.infinity,
                    height: 100,
                    fit: BoxFit.cover,
                    borderRadius: 12,
                  ),
                ),
                // Favorite button with animation
                Positioned(
                  top: 20,
                  right: 20,
                  child: GestureDetector(
                    onTap: widget.onFavoriteTap,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: widget.isFavorite
                            ? Colors.red.withValues(alpha: 0.1)
                            : Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: Icon(
                          widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(widget.isFavorite),
                          size: 14,
                          color: widget.isFavorite ? Colors.red : AppColors.evergreen,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Food info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.restaurant,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: const Color(0xFF666666),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: AppColors.amberFlame,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            widget.rating.toString(),
                            style: GoogleFonts.montserrat(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.amberFlame,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        widget.deliveryTime,
                        style: GoogleFonts.montserrat(
                          fontSize: 11,
                          color: const Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${widget.price.toStringAsFixed(2)}',
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.turfGreen,
                        ),
                      ),
                      // Add to cart button with bounce animation
                      GestureDetector(
                        onTap: _onAddToCartTap,
                        child: AnimatedBuilder(
                          animation: _addToCartAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _addToCartAnimation.value,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: AppColors.turfGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            );
                          },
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
}

// Floating Navigation Bar
class _FloatingNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const _FloatingNav({
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
            isActive: selectedIndex == 0,
            onTap: () => onItemSelected(0),
          ),
          _NavItem(
            icon: Icons.search,
            activeIcon: Icons.search,
            label: 'Search',
            isActive: selectedIndex == 1,
            onTap: () => onItemSelected(1),
          ),
          _NavItem(
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long,
            label: 'Orders',
            isActive: selectedIndex == 2,
            onTap: () => onItemSelected(2),
          ),
          _NavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
            isActive: selectedIndex == 3,
            onTap: () => onItemSelected(3),
          ),
        ],
      ),
    );
  }
}

// Navigation Item Widget
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.turfGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? Colors.white : AppColors.evergreen,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : AppColors.evergreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Near You Restaurants Section — fetches restaurants from Supabase
class _NearYouSection extends StatefulWidget {
  const _NearYouSection();

  @override
  State<_NearYouSection> createState() => _NearYouSectionState();
}

class _NearYouSectionState extends State<_NearYouSection> {
  final RestaurantRepository _restaurantRepo = RestaurantRepository();
  List<Restaurant> _restaurants = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchRestaurants();
  }

  Future<void> _fetchRestaurants() async {
    try {
      final restaurants = await _restaurantRepo.getAllRestaurants(
        isActive: true,
        isVerified: true,
      );
      if (mounted) {
        setState(() {
          _restaurants = restaurants;
          _isLoading = false;
        });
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Near you',
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.evergreen,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/nearby-merchants');
                },
                child: Text(
                  'View all',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF999999),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Restaurant Cards
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _isLoading
              ? Column(
                  children: List.generate(
                    4,
                    (index) => Padding(
                      padding: EdgeInsets.only(bottom: index < 3 ? 12 : 0),
                      child: _buildRestaurantSkeleton(),
                    ),
                  ),
                )
              : _error != null
                  ? Center(
                      child: Column(
                        children: [
                          Text(
                            'Could not load restaurants',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              color: AppColors.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: _fetchRestaurants,
                            icon: const Icon(Icons.refresh, size: 16, color: AppColors.turfGreen),
                            label: Text('Retry', style: GoogleFonts.montserrat(color: AppColors.turfGreen, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    )
                  : _restaurants.isEmpty
                      ? Center(
                          child: Text(
                            'No restaurants nearby',
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < _restaurants.length; i++) ...[
                              _RestaurantCard(
                                name: _restaurants[i].restaurantName,
                                cuisine: _restaurants[i].description ?? _restaurants[i].businessName,
                                rating: _restaurants[i].rating ?? 0.0,
                                distance: '',
                                imagePath: _restaurants[i].imageUrl ?? '',
                                restaurantId: _restaurants[i].id,
                              ),
                              if (i < _restaurants.length - 1)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
        ),
      ],
    );
  }

  Widget _buildRestaurantSkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SkeletonLoader(width: 80, height: 80, borderRadius: 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(width: 140, height: 16, borderRadius: 4),
                const SizedBox(height: 6),
                SkeletonLoader(width: 100, height: 12, borderRadius: 4),
                const SizedBox(height: 8),
                SkeletonLoader(width: 80, height: 12, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Restaurant Card Widget
class _RestaurantCard extends StatelessWidget {
  final String name;
  final String cuisine;
  final double rating;
  final String distance;
  final String imagePath;
  final String? restaurantId;

  const _RestaurantCard({
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.distance,
    required this.imagePath,
    this.restaurantId,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/merchant-detail',
          arguments: {'restaurantId': restaurantId},
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Restaurant Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: CachedImage(
                imagePath: imagePath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                borderRadius: 12,
              ),
            ),
            const SizedBox(width: 16),
            // Restaurant Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.evergreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cuisine,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: const Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: AppColors.amberFlame,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            rating.toString(),
                            style: GoogleFonts.montserrat(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.amberFlame,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Text(
                        distance,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.turfGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Arrow Icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.turfGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.turfGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Special Offer Section — fetches the highest-rated restaurant from Supabase
class _SpecialOfferSection extends StatefulWidget {
  const _SpecialOfferSection();

  @override
  State<_SpecialOfferSection> createState() => _SpecialOfferSectionState();
}

class _SpecialOfferSectionState extends State<_SpecialOfferSection> {
  final RestaurantRepository _restaurantRepo = RestaurantRepository();
  Restaurant? _restaurant;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFeatured();
  }

  Future<void> _fetchFeatured() async {
    try {
      final restaurant = await _restaurantRepo.getFeaturedRestaurant();
      if (mounted) {
        setState(() {
          _restaurant = restaurant;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        child: SkeletonLoader(
          width: double.infinity,
          height: 280,
          borderRadius: 20,
        ),
      );
    }

    if (_restaurant == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Special Offer',
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.evergreen,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/nearby-merchants');
                },
                child: Text(
                  'See all',
                  style: GoogleFonts.montserrat(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF999999),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Special Offer Card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/merchant-detail',
                arguments: {'restaurantId': _restaurant!.id},
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: CachedImage(
                        imagePath: _restaurant!.imageUrl ?? '',
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        borderRadius: 0,
                      ),
                    ),
                  ),
                  // Info
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _restaurant!.restaurantName,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.evergreen,
                          ),
                        ),
                        if (_restaurant!.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _restaurant!.description!,
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              color: const Color(0xFF666666),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: AppColors.amberFlame,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  (_restaurant!.rating ?? 0.0).toStringAsFixed(1),
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.amberFlame,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.amberFlame, AppColors.lightGold],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Featured',
                                style: GoogleFonts.montserrat(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.evergreen,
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
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
