import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../config/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification settings
  bool _profileUpdateNotifications = true;
  bool _contactSyncNotifications = true;
  bool _securityNotifications = true;
  bool _marketingNotifications = false;

  // Privacy settings
  bool _shareProfilePublicly = false;
  bool _allowContactDiscovery = true;
  bool _shareAnalytics = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Account Section
              _buildSectionHeader('Account'),
              _buildAccountSettings(authProvider),
              
              const SizedBox(height: 24),
              
              // Notifications Section
              _buildSectionHeader('Notifications'),
              _buildNotificationSettings(),
              
              const SizedBox(height: 24),
              
              // Privacy Section
              _buildSectionHeader('Privacy'),
              _buildPrivacySettings(),
              
              const SizedBox(height: 24),
              
              // About Section
              _buildSectionHeader('About'),
              _buildAboutSettings(),
              
              const SizedBox(height: 24),
              
              // Danger Zone
              _buildSectionHeader('Danger Zone'),
              _buildDangerZone(authProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings(AuthProvider authProvider) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit Profile'),
            subtitle: const Text('Update your professional information'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Edit Profile');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email Settings'),
            subtitle: Text(authProvider.user?.corporateEmail ?? ''),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Email Settings');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Phone Settings'),
            subtitle: Text(authProvider.user?.cellPhone ?? ''),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Phone Settings');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Security'),
            subtitle: const Text('Password and verification settings'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showSecurityOptions(authProvider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Profile Updates'),
            subtitle: const Text('Get notified when your profile is updated'),
            value: _profileUpdateNotifications,
            onChanged: (value) {
              setState(() {
                _profileUpdateNotifications = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Contact Sync'),
            subtitle: const Text('Notifications about contact synchronization'),
            value: _contactSyncNotifications,
            onChanged: (value) {
              setState(() {
                _contactSyncNotifications = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Security Alerts'),
            subtitle: const Text('Important security and login notifications'),
            value: _securityNotifications,
            onChanged: (value) {
              setState(() {
                _securityNotifications = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Marketing'),
            subtitle: const Text('News, tips, and promotional content'),
            value: _marketingNotifications,
            onChanged: (value) {
              setState(() {
                _marketingNotifications = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Public Profile'),
            subtitle: const Text('Allow others to find your profile publicly'),
            value: _shareProfilePublicly,
            onChanged: (value) {
              setState(() {
                _shareProfilePublicly = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Contact Discovery'),
            subtitle: const Text('Let others find you through mutual contacts'),
            value: _allowContactDiscovery,
            onChanged: (value) {
              setState(() {
                _allowContactDiscovery = value;
              });
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Analytics'),
            subtitle: const Text('Help improve IrisSync with usage data'),
            value: _shareAnalytics,
            onChanged: (value) {
              setState(() {
                _shareAnalytics = value;
              });
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Download My Data'),
            subtitle: const Text('Get a copy of your data'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Download Data');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSettings() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About IrisSync'),
            subtitle: const Text('Version 1.0.0'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showAboutDialog();
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            subtitle: const Text('Get help or contact support'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Help & Support');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Terms of Service');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showComingSoonDialog('Privacy Policy');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(AuthProvider authProvider) {
    return Card(
      color: Colors.red.shade50,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red.shade600),
            title: Text(
              'Logout',
              style: TextStyle(color: Colors.red.shade600),
            ),
            subtitle: const Text('Sign out of your account'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showLogoutDialog(authProvider);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red.shade600),
            title: Text(
              'Delete Account',
              style: TextStyle(color: Colors.red.shade600),
            ),
            subtitle: const Text('Permanently delete your account and data'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showDeleteAccountDialog(authProvider);
            },
          ),
        ],
      ),
    );
  }

  void _showComingSoonDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: const Text('This feature is coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About IrisSync'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IrisSync v1.0.0'),
            SizedBox(height: 8),
            Text('Keep your professional identity in sync across all platforms.'),
            SizedBox(height: 16),
            Text('Built with Flutter by the iConnections team.'),
            SizedBox(height: 16),
            Text('© 2026 iConnections LLC'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSecurityOptions(AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              onTap: () {
                Navigator.of(context).pop();
                _showChangePasswordDialog(authProvider);
              },
            ),
            ListTile(
              leading: const Icon(Icons.verified_user),
              title: const Text('Two-Factor Authentication'),
              onTap: () {
                Navigator.of(context).pop();
                _showComingSoonDialog('Two-Factor Authentication');
              },
            ),
            ListTile(
              leading: const Icon(Icons.devices),
              title: const Text('Manage Devices'),
              onTap: () {
                Navigator.of(context).pop();
                _showComingSoonDialog('Device Management');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(AuthProvider authProvider) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your current password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a new password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                ),
                validator: (value) {
                  if (value != newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final success = await authProvider.changePassword(
                  currentPasswordController.text,
                  newPasswordController.text,
                );
                
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success ? 'Password changed successfully' : authProvider.errorMessage ?? 'Failed to change password',
                      ),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This action cannot be undone. This will permanently:'),
            SizedBox(height: 8),
            Text('• Delete your profile and all data'),
            Text('• Remove all synced contacts'),
            Text('• Cancel any active subscriptions'),
            SizedBox(height: 16),
            Text(
              'Are you absolutely sure?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final success = await authProvider.deleteAccount();
              if (mounted) {
                Navigator.of(context).pop();
                if (success) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(authProvider.errorMessage ?? 'Failed to delete account'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }
}