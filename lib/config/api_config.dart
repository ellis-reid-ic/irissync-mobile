class ApiConfig {
  static const String baseUrl = 'https://irissync.iconnections.club/api';
  
  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String verifyEmailEndpoint = '/auth/verify-email';
  static const String verifyPhoneEndpoint = '/auth/verify-phone';
  static const String resendVerificationEndpoint = '/auth/resend-verification';
  
  // Profile endpoints
  static const String profileEndpoint = '/profile';
  static const String changePasswordEndpoint = '/profile/change-password';
  static const String deleteAccountEndpoint = '/profile/delete';
  
  // Contacts endpoints
  static const String syncContactsEndpoint = '/contacts/sync';
  static const String getContactsEndpoint = '/contacts';
  
  // App settings
  static const int contactSyncLimit = 2000;
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 15);
}