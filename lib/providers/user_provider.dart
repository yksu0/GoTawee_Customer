import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

/// User state management provider
/// Manages user authentication and profile data via Supabase
class UserProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // Getters
  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isInitialized => _isInitialized;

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

  /// Check if there's an existing session and load the user profile.
  /// Called on app startup from SplashScreen.
  Future<bool> tryRestoreSession() async {
    try {
      final isAuth = _authRepository.isAuthenticated();
      if (!isAuth) {
        _isInitialized = true;
        notifyListeners();
        return false;
      }

      // We have a session - fetch the user profile
      await _loadUserProfile();
      _isInitialized = true;
      notifyListeners();
      return _user != null;
    } catch (e) {
      debugPrint('Error restoring session: $e');
      _isInitialized = true;
      notifyListeners();
      return false;
    }
  }

  /// Fetch user profile from Supabase users table
  Future<void> _loadUserProfile() async {
    try {
      final profileData = await _authRepository.getUserProfile();
      if (profileData != null) {
        _user = User.fromJson(profileData);
      } else {
        // User exists in auth but no profile row yet - build from auth metadata
        _buildUserFromAuthMetadata();
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
      // Fallback to auth metadata if profile fetch fails
      _buildUserFromAuthMetadata();
    }
  }

  void _buildUserFromAuthMetadata() {
    final authUser = _authRepository.getCurrentUser();
    if (authUser != null) {
      final metadata = authUser.userMetadata ?? {};
      _user = User(
        id: authUser.id,
        authId: authUser.id,
        firstName: metadata['first_name'] as String? ?? '',
        lastName: metadata['last_name'] as String? ?? '',
        email: authUser.email ?? '',
        phone: metadata['phone'] as String?,
        isVerified: authUser.emailConfirmedAt != null,
      );
    }
  }

  /// Login with email and password via Supabase Auth
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _authRepository.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _loadUserProfile();
        _setLoading(false);
        return true;
      } else {
        _setError('Login failed. Please try again.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_getAuthErrorMessage(e.toString()));
      _setLoading(false);
      return false;
    }
  }

  /// Signup with email, password, and profile info via Supabase Auth
  Future<bool> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _authRepository.signUp(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );

      if (response.user != null) {
        await _loadUserProfile();
        _setLoading(false);
        return true;
      } else {
        _setError('Signup failed. Please try again.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_getAuthErrorMessage(e.toString()));
      _setLoading(false);
      return false;
    }
  }

  /// Logout - clears Supabase session and local user state
  Future<void> logout() async {
    try {
      await _authRepository.signOut();
    } catch (e) {
      debugPrint('Error during sign out: $e');
    }
    _user = null;
    _error = null;
    notifyListeners();
  }

  /// Send password reset email
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _setError(null);

    try {
      await _authRepository.resetPassword(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to send reset email. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  /// Update user profile on Supabase
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? address,
    String? avatarUrl,
  }) async {
    if (_user == null) return false;

    _setLoading(true);

    try {
      await _authRepository.updateUserProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        avatarUrl: avatarUrl,
      );

      // Update local user object
      _user = _user!.copyWith(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        address: address,
        avatarUrl: avatarUrl,
      );

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Update failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  /// Refresh the user profile from Supabase
  Future<void> refreshProfile() async {
    await _loadUserProfile();
    notifyListeners();
  }

  String _getAuthErrorMessage(String error) {
    if (error.contains('Invalid login credentials')) {
      return 'Invalid email or password. Please try again.';
    } else if (error.contains('Email not confirmed')) {
      return 'Please verify your email before signing in.';
    } else if (error.contains('already registered')) {
      return 'This email is already registered. Please sign in instead.';
    } else if (error.contains('Invalid email')) {
      return 'Please enter a valid email address.';
    } else if (error.contains('Password')) {
      return 'Password must be at least 6 characters long.';
    } else if (error.contains('network')) {
      return 'Network error. Please check your connection.';
    }
    return 'An error occurred. Please try again.';
  }
}
