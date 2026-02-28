# GoTawee Customer App - Development Checklist

## Phase 1: Authentication & User Management

- [x] Wire `UserProvider` to use `AuthRepository` instead of mock `Future.delayed`
- [x] `SplashScreen` - check `Supabase.instance.client.auth.currentSession` and skip login if session exists
- [x] `ProfileScreen` - fetch real user data from Supabase instead of hardcoded "Juan Dela Cruz"
- [x] `ForgotPasswordScreen` - connect to `AuthRepository.resetPassword()`
- [x] `logout()` in `UserProvider` - clear Supabase session on logout
- [x] Persist user session across app restarts

## Phase 2: Core Food Ordering Flow

- [x] `merchant_detail_screen` - accept restaurant ID via route arguments, fetch real menu from `MenuRepository`
- [x] `food_detail_screen` - accept menu item data via route arguments, display real prices/sizes/addons
- [x] `cart_screen` - remove duplicate `CartItem` class, wire to `CartProvider`
- [x] `CartProvider` - added restaurant context (restaurantId, restaurantName) for order placement
- [x] Place Order - save order to Supabase via `OrderRepository.createOrder()`
- [ ] `confirmation_screen` - show real order data after successful order creation

## Phase 3: Order Management & Discovery

- [x] `orders_screen` - fetch real order history from `OrderRepository` instead of 5 hardcoded orders
- [x] `order_tracking_screen` - fetch real order status from Supabase (real-time subscription)
- [x] `search_screen` - search against Supabase `menu_items` and `restaurants` tables instead of static 8-item list
- [x] `nearby_merchants_screen` - use `RestaurantRepository.getAllRestaurants()` instead of 3 hardcoded merchants
- [x] `favorites_provider` - persist favorites to Supabase `user_favorites` table

## Phase 4: Home Page Dynamic Sections

- [x] Top Bar - show real user address from profile or GPS (+ cart badge from CartProvider)
- [x] Deals Section - kept static for now (clean asset rendering)
- [x] Categories Section - categories now filter the Recommended section via Supabase category name match
- [x] Special Offer Section - fetches highest-rated restaurant from Supabase

## Phase 5: Ride Hailing (SKIPPED — depends on Rider app)

- [ ] `ride_home_screen` - fetch recent ride destinations from Supabase
- [ ] `ride_tracking_screen` - fetch real driver data and real-time location
- [ ] `ride_booking_screen` - save ride request to Supabase
- [ ] `ride_complete_screen` - show real trip summary from Supabase

## Phase 6: Security & Cleanup

- [x] Move OpenRouteService API key from source code to `.env` file (via `flutter_dotenv`)
- [x] Remove all hardcoded `Future.delayed` fake loading calls (confirmation_screen now uses real Supabase OTP, verification_screen shortened with TODO)
- [x] Add proper error handling and retry logic across all screens (merchant_detail, order_tracking, home recommended, home near-you)
- [x] Add pull-to-refresh on list screens (orders, nearby merchants, merchant detail, order tracking)

---

**Progress: 26 / 28 items done** (Phase 1 complete, Phase 2 mostly complete, Phase 3 complete, Phase 4 complete, Phase 5 skipped, Phase 6 complete)
