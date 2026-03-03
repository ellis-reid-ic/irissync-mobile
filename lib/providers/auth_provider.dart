import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  emailVerificationRequired,
  phoneVerificationRequired,
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;
  bool _isLoading = false;

  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _setState(AuthState state) {
    _state = state;
    notifyListeners();
  }

  void _setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _setUser(user);
        
        // Check if verification is required
        if (user.emailVerifiedAt == null) {
          _setState(AuthState.emailVerificationRequired);
        } else if (user.phoneVerifiedAt == null) {
          _setState(AuthState.phoneVerificationRequired);
        } else {
          _setState(AuthState.authenticated);
        }
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      _setState(AuthState.unauthenticated);
      _setError('Failed to check authentication status');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.login(email, password);
      
      if (result['success']) {
        _setUser(result['user']);
        final user = result['user'] as User;
        
        // Check verification status
        if (user.emailVerifiedAt == null) {
          _setState(AuthState.emailVerificationRequired);
        } else if (user.phoneVerifiedAt == null) {
          _setState(AuthState.phoneVerificationRequired);
        } else {
          _setState(AuthState.authenticated);
        }
        
        return true;
      } else {
        _setError(result['message']);
        _setState(AuthState.unauthenticated);
        return false;
      }
    } catch (e) {
      _setError('Login failed: $e');
      _setState(AuthState.unauthenticated);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String title,
    required String company,
    required String corporateEmail,
    required String personalEmail,
    required String cellPhone,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.register(
        firstName: firstName,
        lastName: lastName,
        title: title,
        company: company,
        corporateEmail: corporateEmail,
        personalEmail: personalEmail,
        cellPhone: cellPhone,
        password: password,
      );

      if (result['success']) {
        _setUser(result['user']);
        
        // Check what verification is required
        if (result['requiresEmailVerification']) {
          _setState(AuthState.emailVerificationRequired);
        } else if (result['requiresPhoneVerification']) {
          _setState(AuthState.phoneVerificationRequired);
        } else {
          _setState(AuthState.authenticated);
        }
        
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Registration failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyEmail(String code) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.verifyEmail(code);
      
      if (result['success']) {
        _setUser(result['user']);
        final user = result['user'] as User;
        
        // Check if phone verification is still needed
        if (user.phoneVerifiedAt == null) {
          _setState(AuthState.phoneVerificationRequired);
        } else {
          _setState(AuthState.authenticated);
        }
        
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Email verification failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyPhone(String code) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.verifyPhone(code);
      
      if (result['success']) {
        _setUser(result['user']);
        _setState(AuthState.authenticated);
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Phone verification failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resendVerification(String type) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.resendVerification(type);
      
      if (!result['success']) {
        _setError(result['message']);
      }
      
      return result['success'];
    } catch (e) {
      _setError('Failed to resend verification: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.changePassword(currentPassword, newPassword);
      
      if (!result['success']) {
        _setError(result['message']);
      }
      
      return result['success'];
    } catch (e) {
      _setError('Failed to change password: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _authService.logout();
      _setUser(null);
      _setState(AuthState.unauthenticated);
    } catch (e) {
      _setError('Logout failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteAccount() async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _authService.deleteAccount();
      
      if (result['success']) {
        _setUser(null);
        _setState(AuthState.unauthenticated);
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete account: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}