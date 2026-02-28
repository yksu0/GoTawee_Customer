import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// User state management provider
/// Manages user authentication and profile data
class UserProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1500));

      // Mock successful login
      _user = User(
        id: 'user_001',
        firstName: 'John',
        lastName: 'Doe',
        email: email,
        phone: '+63 912 345 6789',
        address: 'Old Housing, Bongao',
        isVerified: true,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Login failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Signup
  Future<bool> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1500));

      // Mock successful signup
      _user = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        firstName: firstName,
        lastName: lastName,
        email: email,
        isVerified: false,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Signup failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Logout
  void logout() {
    _user = null;
    _error = null;
    notifyListeners();
  }

  // Update user profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
  }) async {
    if (_user == null) return false;

    _setLoading(true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1000));

      _user = _user!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        address: address,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Update failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Verify user
  Future<bool> verifyUser() async {
    if (_user == null) return false;

    _setLoading(true);

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1500));

      _user = _user!.copyWith(isVerified: true);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Verification failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }
}
