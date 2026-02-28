# Gotawee App — Comprehensive Supabase vs Hardcoded Audit Report

> **Generated for:** All screens, providers, repositories, services, models, and main.dart  
> **Scope:** Identify what is Supabase-connected (dynamic) vs hardcoded/static for every file  

---

## Executive Summary

| Category | Total Files | Supabase-Connected | Partially Dynamic | Fully Hardcoded |
|---|---|---|---|---|
| **Screens** | 20 | 0 | 3 | 17 |
| **Providers** | 3 | 0 | 0 | 3 |
| **Repositories** | 5 | 5 | 0 | 0 |
| **Services** | 3 | 1 | 0 | 2 |
| **Models** | 7 | 0 (data structures) | — | — |
| **main.dart** | 1 | Partial (2 sections) | — | — |

**Key Finding:** The repository/model/service layer is fully Supabase-ready, but almost no screen actually uses it. Only `login_screen.dart`, `signup_screen.dart`, and 2 sections of `main.dart`'s home screen fetch real data from Supabase. Everything else displays hardcoded demo data.

---

## Table of Contents

1. [main.dart](#1-maindart)
2. [Screens](#2-screens)
3. [Providers](#3-providers)
4. [Repositories](#4-repositories)
5. [Services](#5-services)
6. [Models](#6-models)
7. [Critical Issues & Recommendations](#7-critical-issues--recommendations)

---

## 1. main.dart

**File:** `lib/main.dart` (2061 lines)  
**Status:** 🟡 PARTIALLY DYNAMIC

### Supabase Calls
- **Line ~15-25:** `Supabase.initialize()` with `dotenv` for URL + anon key — **REAL**
- **`_RecommendedSection` (~line 1150+):** Calls `MenuRepository().getAllRecommendedItems(limit: 8)` — **REAL Supabase query** (fetches from `menu_items` with `restaurants` join)
- **`_NearYouSection` (~line 1600+):** Calls `RestaurantRepository().getAllRestaurants(isActive: true, isVerified: true)` — **REAL Supabase query**

### Hardcoded Data
| What | Value | Location |
|---|---|---|
| Delivery location | `"Old Housing, Bongao"` | Home screen header |
| Deal card 1 | `"WELCOME50"` — 50% off, code WELCOME50 | `_DealsSection` |
| Deal card 2 | `"FREEDELIVERY"` — Free delivery on orders ₱500+ | `_DealsSection` |
| Deal card 3 | `"STUDENT20"` — 20% student discount | `_DealsSection` |
| Categories | Pizza, Burgers, Asian, Mexican, Fast Food | `_CategoriesSection` |
| Special Offer restaurant | "Golden Feast Kitchen", rating 4.9, 25-35 min, ₱149 | `_SpecialOfferSection` |
| Special Offer image | `assets/assets/training/Meat/89.jpg` | `_SpecialOfferSection` |
| Bottom nav | Home, Search, Orders, Profile tabs | `MainScreen` |

### TODO/Placeholder
- Categories section does not navigate to filtered results
- Deals section codes are not validated against any backend
- Special Offer section is entirely static

---

## 2. Screens

### 2.1 login_screen.dart
**File:** `lib/screens/login_screen.dart` (617 lines)  
**Status:** ✅ SUPABASE-CONNECTED

**Supabase Calls:**
- Uses `AuthRepository().signIn(email, password)` — real Supabase auth

**Hardcoded Data:** None in the auth flow itself.

**Functionality:** REAL — authenticates against Supabase, handles errors, navigates to home on success.

---

### 2.2 signup_screen.dart
**File:** `lib/screens/signup_screen.dart` (741 lines)  
**Status:** ✅ SUPABASE-CONNECTED

**Supabase Calls:**
- Uses `AuthRepository().signUp(email, password, firstName, lastName, phone)` — real Supabase auth + profile creation

**Hardcoded Data:** None in the auth flow.

**Functionality:** REAL — creates Supabase auth user + profile row in `users` table.

---

### 2.3 cart_screen.dart
**File:** `lib/screens/cart_screen.dart` (909 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value | Approx. Line |
|---|---|---|
| Local `CartItem` class | Duplicate of `models/cart_item.dart` (lines 6-22) | ~6 |
| Cart item 1 | 'Chicken Adobo Rice', ₱349 | ~65 |
| Cart item 2 | 'Beef Tapa Rice', ₱449 | ~73 |
| Restaurant name | 'Golden Spoon Restaurant' | ~80 |
| Delivery address | '123 Rizal Street, Bongao, Tawi-Tawi' | ~42 |
| Alternate address | '123 Main Street, Downtown, Metro Manila, Philippines' | ~525 |
| Delivery fee | ₱150 (free over ₱1,250 subtotal) | ~95 |
| Service fee | ₱25 | ~96 |
| Promo code 1 | 'WELCOME50' → ₱125 discount | ~110 |
| Promo code 2 | 'SAVE20' → ₱50 discount | ~113 |
| Estimated delivery | '25-35 min' | ~878 |
| Payment methods | Credit Card, Cash on Delivery, GCash/PayMaya | ~560 |

**Issues:**
- Does **NOT** use `CartProvider` at all — has its own local state
- Loading simulated with `Future.delayed(Duration(milliseconds: 1200))`
- Place Order button navigates to `/order-tracking` without creating an order in Supabase
- Has a duplicate `CartItem` class that conflicts with `models/cart_item.dart`

---

### 2.4 confirmation_screen.dart
**File:** `lib/screens/confirmation_screen.dart` (540 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
- Simulated email verification with `Future.delayed(Duration(milliseconds: 1500))`
- Auto-navigates to `/login` after showing success

**Issues:**
- Does NOT call Supabase OTP or email verification APIs
- Purely UI — sets `_isVerified = true` locally

---

### 2.5 food_detail_screen.dart
**File:** `lib/screens/food_detail_screen.dart` (737 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value | Approx. Line |
|---|---|---|
| Food name | 'Grilled Beef Steak' | ~30 |
| Base price | ₱1,249 | ~31 |
| Rating | 4.9 (245 reviews) | ~32 |
| Description | Long text about premium beef | ~34 |
| Sizes | Small/6oz (+₱0), Medium/8oz (+₱200), Large/12oz (+₱400) | ~48 |
| Add-ons | Extra Sauce ₱100, Garlic Butter ₱150, Grilled Mushrooms ₱225, Side Salad ₱250 | ~55 |
| Nutrition | 450 cal, 35g protein, 12g carbs, 28g fat | ~62 |
| Related item 1 | 'BBQ Ribs' ₱1,149 | ~68 |
| Related item 2 | 'Lamb Chops' ₱1,449 | ~69 |
| Related item 3 | 'Grilled Salmon' ₱1,349 | ~70 |
| Related item 4 | 'Pork Tenderloin' ₱1,199 | ~71 |
| All images | Local assets (`assets/assets/training/...`) | throughout |

**Issues:**
- Does not accept a menu item ID parameter from navigation
- Does not fetch from `MenuRepository`
- "Add to Cart" does not interact with `CartProvider`

---

### 2.6 forgot_password_screen.dart
**File:** `lib/screens/forgot_password_screen.dart` (454 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
- Sets `_emailSent = true` directly on button press
- Auto-redirects to `/login` after 4-second timer

**Issues:**
- Does **NOT** call `AuthRepository().resetPassword()` — the repository method exists and works
- Password reset is purely a UI animation, no email is actually sent

---

### 2.7 merchant_detail_screen.dart
**File:** `lib/screens/merchant_detail_screen.dart` (1054 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value | Approx. Line |
|---|---|---|
| Restaurant name | 'Golden Spoon Restaurant' | ~35 |
| Rating | 4.8 (1.2k+ ratings) | ~36 |
| Delivery time | '25-35 min' | ~37 |
| Distance | '1.2 km' | ~38 |
| Cuisine type | 'Asian Cuisine • Rice Dishes • Filipino' | ~39 |
| Min order | ₱200 | ~40 |
| Delivery fee | '₱49' | ~41 |
| Promo | '20% off on first order' | ~42 |
| Categories | All Menu, Popular, Rice Dishes, Noodles, Seafood, Desserts | ~44 |
| Menu item 1 | 'Chicken Adobo Rice' ₱249, rating 4.8 | ~55 |
| Menu item 2 | 'Beef Tapa Rice' ₱299, 4.9 | ~62 |
| Menu item 3 | 'Grilled Bangus' ₱349, 4.7 | ~69 |
| Menu item 4 | 'Pork Sisig Rice' ₱279, 4.6 | ~76 |
| Menu item 5 | 'Fried Chicken Rice' ₱229, 4.5 | ~83 |
| Menu item 6 | 'Pancit Canton' ₱199, 4.4 | ~90 |
| All images | Local assets | throughout |

**Issues:**
- Does not accept a restaurant ID and fetch from `RestaurantRepository` + `MenuRepository`
- Has local `_cartCount` / `_cartTotal` state instead of using `CartProvider`
- "Add to Cart" increments local counters only

---

### 2.8 nearby_merchants_screen.dart
**File:** `lib/screens/nearby_merchants_screen.dart` (508 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Merchant 1 | 'Golden Spoon Restaurant', 4.8 rating, 1.2km, 25-35 min, 'Asian • Filipino • Rice' |
| Merchant 2 | 'Sweet Treats Bakery', 4.9, 0.8km, 15-25 min, 'Bakery • Desserts • Coffee' |
| Merchant 3 | 'Noodle House', 4.7, 1.5km, 30-40 min, 'Chinese • Noodles • Asian' |
| Filter tags | All, Nearby, Popular, Fastest Delivery, Budget Friendly |
| All images | Local assets |

**Issues:**
- Does not use `RestaurantRepository().getNearbyRestaurants()`
- Does not use device GPS location
- Loading simulated with `Future.delayed`

---

### 2.9 orders_screen.dart
**File:** `lib/screens/orders_screen.dart` (515 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Order 1 | #GO-2412-0158, 'Golden Spoon Restaurant', 'Delivered', Dec 15 2024, 2 items, ₱547 |
| Order 2 | #GO-2412-0145, 'Sweet Treats Bakery', 'Delivered', Dec 14 2024, 3 items, ₱423 |
| Order 3 | #GO-2412-0139, 'Noodle House', 'Cancelled', Dec 13 2024, 1 item, ₱199 |
| Order 4 | #GO-2412-0128, 'Golden Spoon Restaurant', 'Delivered', Dec 12 2024, 4 items, ₱892 |
| Order 5 | #GO-2412-0115, 'Sweet Treats Bakery', 'Delivered', Dec 11 2024, 2 items, ₱315 |

**Issues:**
- Does **NOT** use `OrderRepository().getUserOrders()`
- Loading simulated with `Future.delayed(Duration(milliseconds: 1500))`

---

### 2.10 order_tracking_screen.dart
**File:** `lib/screens/order_tracking_screen.dart` (825 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Order ID | '#GO-2412-0158' |
| Estimated delivery | '25-30 min' |
| Driver name | 'Miguel Santos' |
| Vehicle | 'Honda Click 150i Red' |
| Driver rating | 4.9 (245 trips) |
| Tracking steps | Order Confirmed → Preparing → On the Way → Delivered |
| Map | Static image `assets/assets/map-tracking.png` |

**Issues:**
- Does NOT use `OrderRepository().subscribeToOrder()` (real-time stream exists but unused)
- Does NOT use `RiderRepository().subscribeToRiderLocation()`
- Progress is simulated: `Timer.periodic` advances a step every 5 seconds
- Map is a static PNG, not a live map

---

### 2.11 profile_screen.dart
**File:** `lib/screens/profile_screen.dart` (661 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| User name | 'Juan Dela Cruz' |
| Email | 'juan.delacruz@email.com' |
| Initials avatar | 'JD' |
| Member since | 'Member since Nov 2024' |
| Orders count | 24 |
| Total spent | ₱8,450 |
| Addresses count | 3 |
| Recent orders | Same 3 orders as orders_screen |

**Issues:**
- Does NOT use `UserProvider` or `AuthRepository().getUserProfile()`
- Loading simulated with `Future.delayed(Duration(milliseconds: 1000))`
- Logout button does NOT call `AuthRepository().signOut()`

---

### 2.12 search_screen.dart
**File:** `lib/screens/search_screen.dart` (490 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Search items | 8 items (mix of foods + restaurants) with local asset images |
| Popular searches | Pizza, Burger, Sushi, Pasta, Chicken, Rice |
| Recent searches | 'Chicken Adobo', 'Burger Palace', 'Pancit Canton' |

**Issues:**
- Does NOT use `MenuRepository().searchMenuItems()` or `RestaurantRepository().searchRestaurants()`
- Filtering is purely local string matching on hardcoded list

---

### 2.13 splash_screen.dart
**File:** `lib/screens/splash_screen.dart` (586 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
- Navigates to `/login` after 3-second animation

**Issues:**
- Does NOT check `Supabase.instance.client.auth.currentSession` for auto-login
- A logged-in user must re-login every time the app restarts

---

### 2.14 ride_home_screen.dart
**File:** `lib/screens/ride_home_screen.dart` (555 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Pickup location | 'Old Housing, Bongao' |
| Recent destination 1 | 'Tawi-Tawi Regional Medical Center', 5.2 km, ₱45 |
| Recent destination 2 | 'Bongao Public Market', 2.8 km, ₱30 |
| Recent destination 3 | 'MSU - Tawi-Tawi', 7.5 km, ₱55 |
| Recent destination 4 | 'Bongao Airport', 4.1 km, ₱40 |
| Promo banner | '20% Off Your Next Ride!' code RIDE20 |

**Issues:**
- Recent destinations are static, not fetched from user's order history
- Does not use GPS for current pickup location

---

### 2.15 ride_booking_screen.dart
**File:** `lib/screens/ride_booking_screen.dart` (915 lines)  
**Status:** 🟡 PARTIALLY DYNAMIC

**Supabase Calls:** NONE (but uses real external APIs)

**Real/Dynamic Features:**
- `LocationService` for real GPS positioning
- `RoutingService` for real OpenRouteService API route calculation
- Nominatim geocoding API for destination search (live HTTP calls)
- `flutter_map` with real OpenStreetMap tiles

**Hardcoded Data:**
| What | Value |
|---|---|
| Default map center | Bongao, Tawi-Tawi (5.0292, 119.7731) |
| Popular destinations | Hospital (5.0310, 119.7680), Capitol (5.0285, 119.7745), Market (5.0275, 119.7715), School (5.0320, 119.7760), Airport (5.0195, 119.7630), Port (5.0255, 119.7690) |
| Vehicle types | Habal (₱40 base), Tricycle (₱50 base), Van (₱80 base) |

**Issues:**
- Ride booking is NOT saved to Supabase (no order/ride record created)
- Does not use `RiderRepository` to find/assign a driver
- Popular destination coordinates are hardcoded (could come from a Supabase table)

---

### 2.16 ride_booking_screen_v2.dart
**File:** `lib/screens/ride_booking_screen_v2.dart`  
**Status:** ⬜ EMPTY FILE (0 lines of code)

---

### 2.17 ride_tracking_screen.dart
**File:** `lib/screens/ride_tracking_screen.dart` (789 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Driver name | 'Carlos Santos' |
| Driver rating | 4.9 (245 rides) |
| Vehicle | 'Honda Click 125i', plate 'ABC-1234' |
| Trip distance | 5.2 km |
| Trip duration | 12 min |
| Fare | ₱45 |

**Issues:**
- Uses `flutter_map` for live map display BUT the route is simulated (not from RoutingService)
- Driver movement simulated with `Timer.periodic` every 2 seconds
- Does NOT use `RiderRepository().subscribeToRiderLocation()`

---

### 2.18 ride_complete_screen.dart
**File:** `lib/screens/ride_complete_screen.dart` (370 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Trip distance | 5.2 km |
| Trip duration | 12 min |
| Fare | ₱45 |

**Issues:**
- Rating UI is present but does NOT save rating to Supabase
- "Done" navigates home without recording anything

---

### 2.19 user_information_screen.dart
**File:** `lib/screens/user_information_screen.dart` (1212 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
- Country codes list (PH +63, US +1, etc.)
- Countries list for nationality selection
- Document types (National ID, Passport, Driver's License, etc.)
- All form fields are local state only

**Issues:**
- KYC/user information form does NOT save to Supabase
- No call to `AuthRepository().updateUserProfile()`
- Completed form just shows a success dialog and navigates away

---

### 2.20 verification_screen.dart
**File:** `lib/screens/verification_screen.dart` (1243 lines)  
**Status:** ❌ FULLY HARDCODED

**Supabase Calls:** NONE

**Hardcoded Data:**
- Simulated processing steps with `Future.delayed`:
  - "Uploading documents..." (1500ms)
  - "Verifying identity..." (2000ms)  
  - "Processing..." (1500ms)

**Issues:**
- Does NOT upload ID images to Supabase Storage
- Does NOT save verification status to Supabase
- Entire verification is just animated UI with fake progress

---

## 3. Providers

### 3.1 cart_provider.dart
**File:** `lib/providers/cart_provider.dart`  
**Status:** ❌ IN-MEMORY ONLY (No Supabase)

**Supabase Calls:** NONE

**Functionality:** Manages cart items in memory using `ChangeNotifier`. Has add, remove, update quantity, clear methods.

**Hardcoded Data:**
| What | Value |
|---|---|
| Promo code 1 | `'WELCOME50'` → ₱125 discount |
| Promo code 2 | `'SAVE20'` → ₱50 discount |

**Issues:**
- Cart is not synced with Supabase (lost on app restart)
- Promo codes validated client-side only (no server validation)
- `cart_screen.dart` doesn't even use this provider — it has its own local state

---

### 3.2 favorites_provider.dart
**File:** `lib/providers/favorites_provider.dart`  
**Status:** ❌ IN-MEMORY ONLY (No Supabase)

**Supabase Calls:** NONE

**Functionality:** Manages a `Set<String>` of favorite item IDs in memory.

**Issues:**
- Favorites lost on app restart
- Not synced with any `favorites` table in Supabase

---

### 3.3 user_provider.dart
**File:** `lib/providers/user_provider.dart`  
**Status:** ❌ COMPLETELY MOCK

**Supabase Calls:** NONE

**Hardcoded Data:**
| What | Value |
|---|---|
| Mock user ID | `'user_001'` |
| Mock first name | `'John'` |
| Mock last name | `'Doe'` |
| Mock email | `'john.doe@example.com'` |
| Mock phone | `'+63 912 345 6789'` |
| Mock address | `'Old Housing, Bongao, Tawi-Tawi'` |

**Issues:**
- `login()` method creates a hardcoded `User` object — does NOT call `AuthRepository`
- `updateProfile()`, `logout()` use `Future.delayed` to simulate API calls
- Does NOT read from `Supabase.instance.client.auth.currentUser`
- This provider completely bypasses the real auth system

---

## 4. Repositories

### 4.1 auth_repository.dart
**File:** `lib/repositories/auth_repository.dart` (118 lines)  
**Status:** ✅ FULLY SUPABASE-CONNECTED

**Supabase Calls:**
| Method | Supabase Operation |
|---|---|
| `signUp()` | `supabase.auth.signUp()` + insert into `users` table |
| `signIn()` | `supabase.auth.signInWithPassword()` |
| `signOut()` | `supabase.auth.signOut()` |
| `resetPassword()` | `supabase.auth.resetPasswordForEmail()` |
| `getUserProfile()` | `select` from `users` where `auth_id` matches |
| `updateUserProfile()` | `update` on `users` table |

**Issues:** None — fully functional. The problem is that many screens don't use it.

---

### 4.2 menu_repository.dart
**File:** `lib/repositories/menu_repository.dart` (250 lines)  
**Status:** ✅ FULLY SUPABASE-CONNECTED

**Supabase Calls:**
| Method | Supabase Operation |
|---|---|
| `getRestaurantCategories()` | Select from `menu_categories` by restaurant_id |
| `getRestaurantMenuItems()` | Select from `menu_items` with category join |
| `getMenuItemsByCategory()` | Select from `menu_items` filtered by category_id |
| `getFeaturedItems()` | Select from `menu_items` where `is_featured = true` |
| `searchMenuItems()` | `ilike` search on `menu_items` |
| `createMenuItem()` | Insert into `menu_items` |
| `updateMenuItem()` | Update `menu_items` by id |
| `deleteMenuItem()` | Delete from `menu_items` |
| `createCategory()` | Insert into `menu_categories` |
| `updateCategory()` | Update `menu_categories` |
| `deleteCategory()` | Delete from `menu_categories` |
| `getAllRecommendedItems()` | Select from `menu_items` joined with `restaurants`, filtered by `is_featured` + `is_available` |

**Issues:** None — fully functional.

---

### 4.3 order_repository.dart
**File:** `lib/repositories/order_repository.dart` (159 lines)  
**Status:** ✅ FULLY SUPABASE-CONNECTED

**Supabase Calls:**
| Method | Supabase Operation |
|---|---|
| `getUserOrders()` | Select from `orders` with `restaurants`, `riders` joins |
| `getOrderById()` | Select single order with joins |
| `createOrder()` | Insert into `orders` + `order_items` (transaction) |
| `cancelOrder()` | Update order status to 'cancelled' |
| `subscribeToOrder()` | Real-time stream on `orders` table filtered by id |

**Issues:** None — fully functional. Not used by `orders_screen.dart` or `order_tracking_screen.dart`.

---

### 4.4 restaurant_repository.dart
**File:** `lib/repositories/restaurant_repository.dart` (117 lines)  
**Status:** ✅ FULLY SUPABASE-CONNECTED

**Supabase Calls:**
| Method | Supabase Operation |
|---|---|
| `getAllRestaurants()` | Select from `restaurants` with optional `is_active`/`is_verified` filters |
| `getRestaurantById()` | Select single restaurant by id |
| `getNearbyRestaurants()` | RPC call `get_nearby_restaurants` with lat/lng/radius |
| `searchRestaurants()` | `ilike` search on `restaurants` |

**Issues:** None — fully functional. Not used by `nearby_merchants_screen.dart` or `merchant_detail_screen.dart`.

---

### 4.5 rider_repository.dart
**File:** `lib/repositories/rider_repository.dart` (140 lines)  
**Status:** ✅ FULLY SUPABASE-CONNECTED

**Supabase Calls:**
| Method | Supabase Operation |
|---|---|
| `getAvailableRiders()` | Select from `riders` where `is_available = true` |
| `getRiderById()` | Select single rider by id |
| `getNearestAvailableRider()` | RPC call `get_nearest_rider` with lat/lng |
| `subscribeToRiderLocation()` | Real-time stream on `riders` table filtered by id |

**Issues:** None — fully functional. Not used by any ride screen.

---

## 5. Services

### 5.1 supabase_service.dart
**File:** `lib/services/supabase_service.dart` (108 lines)  
**Status:** ✅ SUPABASE-CONNECTED (Singleton wrapper)

**Functionality:** Provides a clean singleton API around `Supabase.instance.client` with methods for auth, CRUD, and real-time subscriptions.

**Issues:** None.

---

### 5.2 location_service.dart
**File:** `lib/services/location_service.dart` (68 lines)  
**Status:** ✅ FUNCTIONAL (uses geolocator, not Supabase)

**Functionality:** Real GPS — `checkPermissions()`, `getCurrentPosition()`, `getPositionStream()`

**Issues:** None.

---

### 5.3 routing_service.dart
**File:** `lib/services/routing_service.dart` (173 lines)  
**Status:** 🔴 SECURITY ISSUE

**Functionality:** Real route calculation via OpenRouteService API. Real fare calculation.

**Hardcoded Data:**
| What | Value | Line |
|---|---|---|
| **API Key** | `'eyJvcmci...'` (JWT exposed in source) | ~37 |
| Motorcycle fare | ₱40 base + ₱10/km | fare calc |
| Car fare | ₱50 base + ₱15/km | fare calc |
| Premium fare | ₱80 base + ₱20/km | fare calc |

**Issues:**
- **CRITICAL: API key hardcoded in source code** — should be in `.env` or fetched from Supabase
- Fare rates hardcoded client-side — should be configurable from backend

---

## 6. Models

All models are data structures with `fromJson()` / `toJson()` methods. They are Supabase-ready.

| Model | File | Status | Notes |
|---|---|---|---|
| `User` | `lib/models/user.dart` | ✅ Supabase-ready | Has `fromJson`/`toJson`, maps to `users` table |
| `Restaurant` | `lib/models/restaurant.dart` | ✅ Supabase-ready | Full model with lat/lng, hours, ratings |
| `MenuItem` | `lib/models/menu_item.dart` (209 lines) | ✅ Supabase-ready | Includes `CustomizationOption`, `MenuCategory` |
| `OrderModel` | `lib/models/order_model.dart` (219 lines) | ✅ Supabase-ready | Full model with `OrderItem`, status enum |
| `Order` | `lib/models/order.dart` (103 lines) | ⚠️ Duplicate | Simpler model used by hardcoded screens |
| `Rider` | `lib/models/rider.dart` | ✅ Supabase-ready | Vehicle info, location, stats |
| `CartItem` | `lib/models/cart_item.dart` | ⚠️ Simple | Basic model, also duplicated inside `cart_screen.dart` |

**Issues:**
- Two order models exist (`order.dart` and `order_model.dart`) — should consolidate
- `CartItem` is duplicated inside `cart_screen.dart` with a separate local class

---

## 7. Critical Issues & Recommendations

### 🔴 Critical

1. **API Key Exposure** — OpenRouteService API key is hardcoded in `routing_service.dart`. Move to `.env` file or fetch from Supabase config table.

2. **Auth State Not Persisted** — `splash_screen.dart` doesn't check `Supabase.instance.client.auth.currentSession`. Users must re-login every app restart.

3. **UserProvider Bypasses Real Auth** — `user_provider.dart` creates fake users instead of using `AuthRepository`. After real login, the user profile shown is still "John Doe".

4. **Cart Screen Ignores CartProvider** — `cart_screen.dart` has its own duplicate `CartItem` class and hardcoded items, completely ignoring the existing `CartProvider`.

### 🟠 High Priority

5. **17 of 20 screens are fully hardcoded** — The repository layer is ready. Screens need to be rewired to use repositories.

6. **Forgot Password Doesn't Work** — `forgot_password_screen.dart` never calls `AuthRepository().resetPassword()` despite the method being fully implemented.

7. **No Orders Created** — The "Place Order" flow (cart → tracking) never calls `OrderRepository().createOrder()`. No orders are saved to Supabase.

8. **No Ride Records** — Ride booking never creates a record in Supabase. `RiderRepository` is never used.

9. **Client-Side Promo Validation** — Promo codes (`WELCOME50`, `SAVE20`, `FREEDELIVERY`, `STUDENT20`, `RIDE20`) are all hardcoded in the client. No server-side validation.

### 🟡 Medium Priority

10. **Duplicate Models** — `order.dart` vs `order_model.dart`, and `CartItem` duplicated in `cart_screen.dart`.

11. **Favorites Not Persisted** — `FavoritesProvider` is in-memory only. Need a `favorites` table in Supabase.

12. **Cart Not Persisted** — `CartProvider` is in-memory only. Consider Supabase sync or local storage.

13. **Verification/KYC is Fake** — `verification_screen.dart` and `user_information_screen.dart` are pure UI with no backend integration.

14. **Fare Rates Hardcoded** — Should be in a Supabase config table so they can be updated without app releases.

### 🟢 Low Priority

15. **Empty File** — `ride_booking_screen_v2.dart` is empty.

16. **Inconsistent Addresses** — Cart shows "123 Rizal Street, Bongao" AND "123 Main Street, Downtown, Metro Manila" in different parts.

17. **Static Map in Order Tracking** — Uses a PNG image instead of live `flutter_map`.

---

## Connection Matrix

```
Screen                    → Repository/Service Used    → Data Source
─────────────────────────────────────────────────────────────────────
login_screen              → AuthRepository             → ✅ Supabase
signup_screen             → AuthRepository             → ✅ Supabase  
main.dart (Recommended)   → MenuRepository             → ✅ Supabase
main.dart (Near You)      → RestaurantRepository       → ✅ Supabase
ride_booking_screen       → LocationService+RoutingService → ✅ GPS + OpenRouteService API
main.dart (other sections)→ (none)                     → ❌ Hardcoded
cart_screen               → (none)                     → ❌ Hardcoded
food_detail_screen        → (none)                     → ❌ Hardcoded
merchant_detail_screen    → (none)                     → ❌ Hardcoded
nearby_merchants_screen   → (none)                     → ❌ Hardcoded
orders_screen             → (none)                     → ❌ Hardcoded
order_tracking_screen     → (none)                     → ❌ Hardcoded
profile_screen            → (none)                     → ❌ Hardcoded
search_screen             → (none)                     → ❌ Hardcoded
splash_screen             → (none)                     → ❌ Hardcoded
forgot_password_screen    → (none)                     → ❌ Hardcoded
confirmation_screen       → (none)                     → ❌ Hardcoded
ride_home_screen          → (none)                     → ❌ Hardcoded
ride_tracking_screen      → (none)                     → ❌ Hardcoded
ride_complete_screen      → (none)                     → ❌ Hardcoded
user_information_screen   → (none)                     → ❌ Hardcoded
verification_screen       → (none)                     → ❌ Hardcoded
```

---

## Suggested Wiring Priority

**Phase 1 — Quick Wins (use existing repos as-is):**
1. `splash_screen.dart` → Check auth session for auto-login
2. `forgot_password_screen.dart` → Call `AuthRepository().resetPassword()`
3. `profile_screen.dart` → Call `AuthRepository().getUserProfile()`
4. `user_provider.dart` → Replace mock with `AuthRepository` calls
5. `orders_screen.dart` → Call `OrderRepository().getUserOrders()`

**Phase 2 — Core Features:**
6. `merchant_detail_screen.dart` → Accept restaurant ID, use `RestaurantRepository` + `MenuRepository`
7. `food_detail_screen.dart` → Accept menu item ID, use `MenuRepository`
8. `nearby_merchants_screen.dart` → Use `RestaurantRepository().getNearbyRestaurants()` + GPS
9. `search_screen.dart` → Use `MenuRepository().searchMenuItems()` + `RestaurantRepository().searchRestaurants()`
10. `cart_screen.dart` → Use `CartProvider`, remove duplicate `CartItem` class

**Phase 3 — Order Flow:**
11. Wire Place Order → `OrderRepository().createOrder()`
12. `order_tracking_screen.dart` → Use `OrderRepository().subscribeToOrder()` + live map
13. Ride booking → Create ride records in Supabase, use `RiderRepository`

**Phase 4 — Polish:**
14. Move API key to `.env`
15. Server-side promo code validation
16. `verification_screen.dart` → Supabase Storage upload
17. Persist favorites + cart
