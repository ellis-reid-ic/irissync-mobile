import 'package:dio/dio.dart';
import '../models/user.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiConfig.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await _apiService.saveTokens(
          data['accessToken'],
          data['refreshToken'],
        );
        return {
          'success': true,
          'user': User.fromJson(data['user']),
        };
      }
      
      return {
        'success': false,
        'message': 'Login failed',
      };
    } on DioException catch (e) {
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
    try {
      final response = await _apiService.post(
        ApiConfig.registerEndpoint,
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'title': title,
          'company': company,
          'corporateEmail': corporateEmail,
          'personalEmail': personalEmail,
          'cellPhone': cellPhone,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        await _apiService.saveTokens(
          data['accessToken'],
          data['refreshToken'],
        );
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'requiresEmailVerification': data['requiresEmailVerification'] ?? false,
          'requiresPhoneVerification': data['requiresPhoneVerification'] ?? false,
        };
      }

      return {
        'success': false,
        'message': 'Registration failed',
      };
    } on DioException catch (e) {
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
    try {
      final response = await _apiService.put(
        ApiConfig.changePasswordEndpoint,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Password changed successfully',
        };
      }

      return {
        'success': false,
        'message': 'Failed to change password',
      };
    } on DioException catch (e) {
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