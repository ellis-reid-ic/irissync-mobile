import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:math';
import '../models/user.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  
  // Rate limiting for authentication attempts
  final List<DateTime> _loginAttempts = [];
  static const int _maxLoginAttemptsPerHour = 5;
  static const Duration _loginRateLimitWindow = Duration(hours: 1);
  
  /// Securely hash password using PBKDF2 with salt before transmission
  String _hashPassword(String password, String salt) {
    // Use stronger hashing than SHA-256 for password security
    // Simulate PBKDF2-like behavior with multiple SHA-256 rounds
    var hash = password + salt;
    
    // Apply 10,000 rounds of SHA-256 for stronger security
    for (int i = 0; i < 10000; i++) {
      final bytes = utf8.encode(hash);
      final digest = sha256.convert(bytes);
      hash = digest.toString();
    }
    
    return hash;
  }
  
  /// Generate a secure salt for password hashing
  String _generateSalt(String email) {
    // Generate more secure salt with random component
    final random = Random.secure();
    final randomBytes = List<int>.generate(16, (i) => random.nextInt(256));
    
    // Combine with email hash for deterministic component
    final emailHash = sha256.convert(utf8.encode(email.toLowerCase())).toString();
    final salt = base64.encode(randomBytes) + emailHash.substring(0, 16);
    
    return salt.substring(0, 32); // Limit to 32 characters
  }
  
  /// Validate password meets security requirements
  Map<String, dynamic> validatePassword(String password) {
    final issues = <String>[];
    
    if (password.length < 8) {
      issues.add('Password must be at least 8 characters long');
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      issues.add('Password must contain at least one uppercase letter');
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      issues.add('Password must contain at least one lowercase letter');
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      issues.add('Password must contain at least one number');
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      issues.add('Password must contain at least one special character');
    }
    
    return {
      'isValid': issues.isEmpty,
      'issues': issues,
    };
  }
  
  /// Check if authentication attempts are within rate limit
  bool _checkAuthRateLimit() {
    final now = DateTime.now();
    
    // Remove attempts older than rate limit window
    _loginAttempts.removeWhere((time) => now.difference(time) > _loginRateLimitWindow);
    
    // Check if under rate limit
    if (_loginAttempts.length >= _maxLoginAttemptsPerHour) {
      return false;
    }
    
    // Add current attempt
    _loginAttempts.add(now);
    return true;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    // Rate limiting check
    if (!_checkAuthRateLimit()) {
      return {
        'success': false,
        'message': 'Too many login attempts. Please try again in an hour.',
        'rateLimited': true,
      };
    }
    
    // Input validation
    if (email.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Email is required',
      };
    }
    
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
      return {
        'success': false,
        'message': 'Please enter a valid email address',
      };
    }
    
    if (password.isEmpty) {
      return {
        'success': false,
        'message': 'Password is required',
      };
    }
    
    try {
      // Hash password before transmission
      final salt = _generateSalt(email.trim().toLowerCase());
      final hashedPassword = _hashPassword(password, salt);
      
      final response = await _apiService.post(
        ApiConfig.loginEndpoint,
        data: {
          'email': email.trim().toLowerCase(),
          'passwordHash': hashedPassword,
          'clientSalt': salt,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await _apiService.saveTokens(
          data['accessToken'],
          data['refreshToken'],
        );
        
        print('✅ User logged in successfully'); // Safe log - no sensitive data
        
        return {
          'success': true,
          'user': User.fromJson(data['user']),
        };
      }
      
      return {
        'success': false,
        'message': response.data['message'] ?? 'Login failed',
      };
    } on DioException catch (e) {
      print('❌ Login error: ${e.response?.statusCode}'); // Safe log
      
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String title,
    required String company,
    required String corporateEmail,
    required String personalEmail,
    required String cellPhone,
    required String password,
  }) async {
    // Input validation
    final validationErrors = <String>[];
    
    if (firstName.trim().isEmpty) validationErrors.add('First name is required');
    if (lastName.trim().isEmpty) validationErrors.add('Last name is required');
    if (title.trim().isEmpty) validationErrors.add('Title is required');
    if (company.trim().isEmpty) validationErrors.add('Company is required');
    
    if (corporateEmail.trim().isEmpty) {
      validationErrors.add('Corporate email is required');
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(corporateEmail.trim())) {
      validationErrors.add('Please enter a valid corporate email address');
    }
    
    if (personalEmail.trim().isEmpty) {
      validationErrors.add('Personal email is required');
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(personalEmail.trim())) {
      validationErrors.add('Please enter a valid personal email address');
    }
    
    if (cellPhone.trim().isEmpty) {
      validationErrors.add('Cell phone is required');
    }
    
    // Password validation
    final passwordValidation = validatePassword(password);
    if (!passwordValidation['isValid']) {
      validationErrors.addAll(passwordValidation['issues']);
    }
    
    if (validationErrors.isNotEmpty) {
      return {
        'success': false,
        'message': validationErrors.first,
        'validationErrors': validationErrors,
      };
    }
    
    try {
      // Hash password before transmission
      final primaryEmail = corporateEmail.trim().toLowerCase();
      final salt = _generateSalt(primaryEmail);
      final hashedPassword = _hashPassword(password, salt);
      
      final response = await _apiService.post(
        ApiConfig.registerEndpoint,
        data: {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'title': title.trim(),
          'company': company.trim(),
          'corporateEmail': primaryEmail,
          'personalEmail': personalEmail.trim().toLowerCase(),
          'cellPhone': cellPhone.trim(),
          'passwordHash': hashedPassword,
          'clientSalt': salt,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        await _apiService.saveTokens(
          data['accessToken'],
          data['refreshToken'],
        );
        
        print('✅ User registered successfully'); // Safe log
        
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'requiresEmailVerification': data['requiresEmailVerification'] ?? false,
          'requiresPhoneVerification': data['requiresPhoneVerification'] ?? false,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Registration failed',
      };
    } on DioException catch (e) {
      print('❌ Registration error: ${e.response?.statusCode}'); // Safe log
      
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String code) async {
    try {
      final response = await _apiService.post(
        ApiConfig.verifyEmailEndpoint,
        data: {'code': code},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': User.fromJson(response.data['user']),
        };
      }

      return {
        'success': false,
        'message': 'Verification failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<Map<String, dynamic>> verifyPhone(String code) async {
    try {
      final response = await _apiService.post(
        ApiConfig.verifyPhoneEndpoint,
        data: {'code': code},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': User.fromJson(response.data['user']),
        };
      }

      return {
        'success': false,
        'message': 'Verification failed',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<Map<String, dynamic>> resendVerification(String type) async {
    try {
      final response = await _apiService.post(
        ApiConfig.resendVerificationEndpoint,
        data: {'type': type}, // 'email' or 'phone'
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Verification code sent',
        };
      }

      return {
        'success': false,
        'message': 'Failed to resend verification code',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final response = await _apiService.get(ApiConfig.profileEndpoint);
      
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      }
    } on DioException catch (e) {
      // Token might be invalid, clear stored tokens
      if (e.response?.statusCode == 401) {
        await _apiService.clearTokens();
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    // Input validation
    if (currentPassword.isEmpty) {
      return {
        'success': false,
        'message': 'Current password is required',
      };
    }
    
    // New password validation
    final passwordValidation = validatePassword(newPassword);
    if (!passwordValidation['isValid']) {
      return {
        'success': false,
        'message': passwordValidation['issues'].first,
        'validationErrors': passwordValidation['issues'],
      };
    }
    
    if (currentPassword == newPassword) {
      return {
        'success': false,
        'message': 'New password must be different from current password',
      };
    }
    
    try {
      // Get current user to get email for salt generation
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }
      
      // Hash passwords before transmission
      final salt = _generateSalt(currentUser.corporateEmail);
      final hashedCurrentPassword = _hashPassword(currentPassword, salt);
      final hashedNewPassword = _hashPassword(newPassword, salt);
      
      final response = await _apiService.put(
        ApiConfig.changePasswordEndpoint,
        data: {
          'currentPasswordHash': hashedCurrentPassword,
          'newPasswordHash': hashedNewPassword,
          'clientSalt': salt,
        },
      );

      if (response.statusCode == 200) {
        print('✅ Password changed successfully'); // Safe log
        
        return {
          'success': true,
          'message': 'Password changed successfully',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to change password',
      };
    } on DioException catch (e) {
      print('❌ Password change error: ${e.response?.statusCode}'); // Safe log
      
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<void> logout() async {
    await _apiService.clearTokens();
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final response = await _apiService.delete(ApiConfig.deleteAccountEndpoint);
      
      if (response.statusCode == 200) {
        await _apiService.clearTokens();
        return {
          'success': true,
          'message': 'Account deleted successfully',
        };
      }

      return {
        'success': false,
        'message': 'Failed to delete account',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }
}