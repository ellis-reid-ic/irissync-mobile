import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Security utilities for data protection and validation
class SecurityUtils {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Hash sensitive data for secure comparison
  static String hashSensitiveData(String data) {
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Generate a cryptographically secure random salt
  static String generateSecureRandomSalt([int length = 32]) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (i) => random.nextInt(256));
    return base64.encode(bytes);
  }
  
  /// Generate a deterministic salt for specific use cases (use sparingly)
  static String generateDeterministicSalt(String seed) {
    // Only use for cases where salt must be reproducible
    final bytes = utf8.encode('${seed}_IrisSync_v1');
    final digest = sha256.convert(bytes);
    return base64.encode(digest.bytes).substring(0, 32);
  }

  /// REMOVED: Custom XOR obfuscation (security risk)
  /// Use FlutterSecureStorage for local data protection instead

  /// Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());
  }

  /// Validate phone number format (basic)
  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  /// Sanitize string input to prevent potential issues
  static String sanitizeInput(String input) {
    return input
        .trim()
        .replaceAll(RegExp(r'[<>"`]'), '') // Remove potentially harmful chars
        .replaceAll("'", "") // Remove single quotes separately
        .replaceAll(RegExp(r'\s+'), ' '); // Normalize whitespace
  }

  /// Mask sensitive data for display (e.g., email -> j***@example.com)
  static String maskEmail(String email) {
    if (email.isEmpty || !isValidEmail(email)) return email;
    
    final parts = email.split('@');
    if (parts.length != 2) return email;
    
    final username = parts[0];
    final domain = parts[1];
    
    if (username.length <= 2) {
      return '${username[0]}***@$domain';
    } else {
      return '${username[0]}${'*' * (username.length - 2)}${username[username.length - 1]}@$domain';
    }
  }

  /// Mask phone number for display (e.g., +1234567890 -> +123***7890)
  static String maskPhone(String phone) {
    if (phone.isEmpty) return phone;
    
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 8) return phone;
    
    final start = digits.substring(0, 3);
    final end = digits.substring(digits.length - 4);
    return '$start${'*' * (digits.length - 7)}$end';
  }

  /// Store sensitive data securely
  static Future<void> storeSensitiveData(String key, String data) async {
    await _storage.write(key: key, value: data);
  }

  /// Retrieve sensitive data securely
  static Future<String?> retrieveSensitiveData(String key) async {
    return await _storage.read(key: key);
  }

  /// Delete sensitive data
  static Future<void> deleteSensitiveData(String key) async {
    await _storage.delete(key: key);
  }

  /// Check if string contains potentially sensitive information
  static bool containsSensitiveData(String text) {
    // Check for patterns that might indicate sensitive data
    final sensitivePatterns = [
      RegExp(r'\b[\w-\.]+@[\w-]+\.[\w-]{2,4}\b'), // Email
      RegExp(r'\b\+?[0-9\s\-\(\)]{10,15}\b'), // Phone
      RegExp(r'\b[0-9]{4}[\s\-]?[0-9]{4}[\s\-]?[0-9]{4}[\s\-]?[0-9]{4}\b'), // Credit card
      RegExp(r'\b[0-9]{3}[\s\-]?[0-9]{2}[\s\-]?[0-9]{4}\b'), // SSN
    ];
    
    return sensitivePatterns.any((pattern) => pattern.hasMatch(text));
  }

  /// Safe logging that masks sensitive data
  static void safePrint(String message) {
    // Only print if not containing sensitive data
    if (!containsSensitiveData(message)) {
      print(message);
    } else {
      print('📝 [REDACTED - Contains sensitive data]');
    }
  }
}