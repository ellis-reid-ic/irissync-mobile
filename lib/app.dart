import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/contact_provider.dart';
import 'services/api_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/verify_email_screen.dart';
import 'screens/verify_phone_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/settings_screen.dart';

class IrisSyncApp extends StatefulWidget {
  const IrisSyncApp({super.key});

  @override
  State<IrisSyncApp> createState() => _IrisSyncAppState();
}

class _IrisSyncAppState extends State<IrisSyncApp> {
  @override
  void initState() {
    super.initState();
    // Initialize API service
    ApiService().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ContactProvider()),
      ],
      child: MaterialApp(
        title: 'IrisSync',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/verify-email': (context) => const VerifyEmailScreen(),
          '/verify-phone': (context) => const VerifyPhoneScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/contacts': (context) => const ContactsScreen(),
          '/settings': (context) => const SettingsScreen(),
        },
        // Handle unknown routes
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const SplashScreen(),
          );
        },
      ),
    );
  }
}