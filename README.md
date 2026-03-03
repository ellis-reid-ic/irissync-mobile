# IrisSync Mobile App

A Flutter mobile application for professional identity synchronization. Keep your professional profile up-to-date across all platforms with one central source of truth.

## Features

### 🎯 Core Functionality
- **Professional Profile Management** - Centralized professional identity
- **Contact Synchronization** - Sync and match phone contacts with the platform
- **Email & Phone Verification** - Secure multi-step verification process
- **Real-time Status Tracking** - Monitor verification status (Verified/Stale/Unverified)

### 📱 User Experience
- **Modern Material Design 3** - Clean, intuitive interface
- **Onboarding Flow** - 3-step introduction to IrisSync
- **Responsive Design** - Optimized for all screen sizes
- **Accessibility Support** - Built with accessibility in mind

### 🔐 Security & Privacy
- **JWT Authentication** - Secure token-based authentication with refresh
- **Encrypted Storage** - Secure local storage for sensitive data
- **Privacy Controls** - Granular privacy and notification settings
- **Multi-factor Verification** - Email and phone verification

## Technology Stack

- **Framework**: Flutter 3.41.0
- **Language**: Dart 3.11.0
- **State Management**: Provider
- **HTTP Client**: Dio
- **Secure Storage**: flutter_secure_storage
- **Fonts**: Google Fonts (Inter)
- **Architecture**: Clean Architecture with Provider pattern

## Project Structure

```
lib/
├── app.dart                    # Main app configuration
├── main.dart                   # Entry point
├── config/
│   ├── api_config.dart        # API endpoints and configuration
│   └── theme.dart             # App theme and colors
├── models/
│   ├── user.dart              # User model
│   └── contact.dart           # Contact model
├── providers/
│   ├── auth_provider.dart     # Authentication state management
│   └── contact_provider.dart  # Contact sync state management
├── services/
│   ├── api_service.dart       # HTTP client and API communication
│   ├── auth_service.dart      # Authentication services
│   └── contact_service.dart   # Contact synchronization services
├── screens/
│   ├── splash_screen.dart     # App launch screen
│   ├── onboarding_screen.dart # User onboarding flow
│   ├── login_screen.dart      # User login
│   ├── register_screen.dart   # User registration
│   ├── verify_email_screen.dart   # Email verification
│   ├── verify_phone_screen.dart   # Phone verification
│   ├── profile_screen.dart    # User profile management
│   ├── contacts_screen.dart   # Contact sync interface
│   └── settings_screen.dart   # App settings
└── widgets/
    └── (reusable UI components)
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.41.0 or later
- Dart SDK 3.11.0 or later
- iOS development: Xcode 14+ and iOS 13+
- Android development: Android Studio and Android API 21+

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/ellis-reid-ic/irissync-mobile.git
   cd irissync-mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint** (optional)
   
   The app is configured to use `https://irissync.iconnections.club/api` by default. To change this:
   - Edit `lib/config/api_config.dart`
   - Update the `baseUrl` constant

4. **Run the app**
   ```bash
   flutter run
   ```

### Platform-specific Setup

#### iOS
- Ensure you have a valid Apple Developer account
- Configure bundle identifier: `io.iconnections.irissync`
- Update `ios/Runner/Info.plist` with required permissions:
  ```xml
  <key>NSContactsUsageDescription</key>
  <string>IrisSync needs access to your contacts to sync your professional network.</string>
  ```

#### Android
- Configure package name: `io.iconnections.irissync`
- Add permissions to `android/app/src/main/AndroidManifest.xml`:
  ```xml
  <uses-permission android:name="android.permission.READ_CONTACTS" />
  ```

## API Integration

The app integrates with the IrisSync backend API at `https://irissync.iconnections.club/api`. 

### Key Endpoints
- `POST /auth/login` - User authentication
- `POST /auth/register` - User registration  
- `POST /auth/verify-email` - Email verification
- `POST /auth/verify-phone` - Phone verification
- `GET /profile` - Get user profile
- `POST /contacts/sync` - Sync contacts to server

### Authentication Flow
1. JWT tokens stored securely using flutter_secure_storage
2. Automatic token refresh on API calls
3. Logout clears all stored authentication data

## Branding

### Colors
- **Primary**: `#692B7E` (Purple)
- **Accent**: `#CC3366` (Pink)
- **Surface**: `#F8F9FA` (Light Gray)
- **Background**: `#FFFFFF` (White)

### Typography
- **Font Family**: Inter (via Google Fonts)
- **Variants**: Regular, Medium (500), SemiBold (600), Bold (700)

## Features in Detail

### Contact Sync
- Requests phone contact permission
- Displays contact count and sync preview
- Handles 2,000 contact limit for individual tier
- Shows matched vs unmatched contacts after sync
- Provides sync statistics and results

### Profile Management
- Displays verification status badge
- Shows professional information (name, title, company)
- Contact information (corporate email, personal email, phone)
- Password change functionality
- Profile editing (coming soon)

### Settings & Privacy
- Notification preferences (profile updates, contact sync, security alerts, marketing)
- Privacy controls (public profile, contact discovery, analytics sharing)
- Account management (logout, delete account)
- Help and support links

## Testing

Run tests using:
```bash
flutter test
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is proprietary software owned by iConnections LLC.

## Support

For technical support or questions about the IrisSync platform, please contact the development team.

---

Built with ❤️ using Flutter by the iConnections team.