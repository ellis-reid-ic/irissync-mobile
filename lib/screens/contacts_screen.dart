import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/contact_provider.dart';
import '../config/theme.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contactProvider = Provider.of<ContactProvider>(context, listen: false);
      if (contactProvider.state == ContactSyncState.initial) {
        contactProvider.requestContactsPermission();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Sync'),
      ),
      body: Consumer<ContactProvider>(
        builder: (context, contactProvider, child) {
          return _buildContent(contactProvider);
        },
      ),
    );
  }

  Widget _buildContent(ContactProvider contactProvider) {
    switch (contactProvider.state) {
      case ContactSyncState.initial:
      case ContactSyncState.loading:
        return const Center(
          child: CircularProgressIndicator(),
        );

      case ContactSyncState.permissionRequired:
        return _buildPermissionScreen(contactProvider);

      case ContactSyncState.contactsLoaded:
        return _buildContactsLoadedScreen(contactProvider);

      case ContactSyncState.syncing:
        return _buildSyncingScreen(contactProvider);

      case ContactSyncState.synced:
        return _buildSyncedScreen(contactProvider);

      case ContactSyncState.error:
        return _buildErrorScreen(contactProvider);
    }
  }

  Widget _buildPermissionScreen(ContactProvider contactProvider) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.contacts,
              color: AppTheme.primaryColor,
              size: 50,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            'Access Your Contacts',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'To sync your professional network, IrisSync needs access to your phone contacts. This helps us keep your connections up-to-date across all platforms.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF6B7280),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: () {
              contactProvider.requestContactsPermission();
            },
            child: const Text('Allow Contact Access'),
          ),
          
          const SizedBox(height: 16),
          
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Skip for now'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsLoadedScreen(ContactProvider contactProvider) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Ready to Sync',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Total Contacts',
                        contactProvider.totalContactsCount.toString(),
                        Icons.contacts,
                      ),
                      _buildStatItem(
                        'To Sync',
                        contactProvider.contactsToSyncCount.toString(),
                        Icons.sync,
                      ),
                    ],
                  ),
                  
                  if (contactProvider.reachedSyncLimit) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Individual tier limit: 2,000 contacts. Only the first 2,000 contacts will be synced.',
                              style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Sync button
          ElevatedButton.icon(
            onPressed: contactProvider.isLoading ? null : () {
              // Show consent dialog before syncing
              _showConsentDialog(context, contactProvider);
            },
            icon: const Icon(Icons.sync),
            label: const Text('Sync to IrisSync'),
          ),
          
          const SizedBox(height: 16),
          
          // Contact list preview
          Expanded(
            child: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Contact Preview',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: contactProvider.phoneContacts.take(10).length,
                      itemBuilder: (context, index) {
                        final contact = contactProvider.phoneContacts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor,
                            child: Text(
                              contact.displayName.isNotEmpty 
                                  ? contact.displayName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(contact.displayName),
                          subtitle: Text(
                            contact.primaryEmail.isNotEmpty 
                                ? contact.primaryEmail 
                                : contact.primaryPhone,
                          ),
                        );
                      },
                    ),
                  ),
                  if (contactProvider.phoneContacts.length > 10)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        '... and ${contactProvider.phoneContacts.length - 10} more contacts',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncingScreen(ContactProvider contactProvider) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 3,
          ),
          SizedBox(height: 24),
          Text(
            'Syncing your contacts...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: TextStyle(
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncedScreen(ContactProvider contactProvider) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Success header
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: Colors.green.shade600,
              size: 40,
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Sync Complete!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Stats
          Row(
            children: [
              Expanded(
                child: _buildResultCard(
                  'Synced',
                  contactProvider.syncedCount.toString(),
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildResultCard(
                  'Matched',
                  contactProvider.matchedCount.toString(),
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildResultCard(
                  'New',
                  contactProvider.unmatchedCount.toString(),
                  Colors.orange,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Matched contacts list
          if (contactProvider.matchedContacts.isNotEmpty) ...[
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Matched Contacts',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: contactProvider.matchedContacts.length,
                    itemBuilder: (context, index) {
                      final contact = contactProvider.matchedContacts[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        title: Text(contact.displayName),
                        subtitle: Text(contact.primaryEmail),
                        trailing: const Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          
          const Spacer(),
          
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen(ContactProvider contactProvider) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.shade400,
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Sync Failed',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          if (contactProvider.errorMessage != null)
            Text(
              contactProvider.errorMessage!,
              style: const TextStyle(color: Color(0xFF6B7280)),
              textAlign: TextAlign.center,
            ),
          
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: () {
              contactProvider.requestContactsPermission();
            },
            child: const Text('Try Again'),
          ),
          
          const SizedBox(height: 16),
          
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: AppTheme.primaryColor,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConsentDialog(BuildContext context, ContactProvider contactProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Contact Sync Consent'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'IrisSync will sync your contacts to help you find professional connections.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your data will be:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('• Encrypted during transmission'),
              const Text('• Used only for professional matching'),
              const Text('• Never shared without your consent'),
              const Text('• Limited to essential contact fields'),
              const SizedBox(height: 16),
              Text(
                'Contacts to sync: ${contactProvider.contactsToSyncCount}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                contactProvider.syncContactsToServer(userConsent: true);
              },
              child: const Text('I Consent'),
            ),
          ],
        );
      },
    );
  }
}