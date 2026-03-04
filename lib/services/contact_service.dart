import 'package:contacts_service/contacts_service.dart' as cs;
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import '../models/contact.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class ContactService {
  final ApiService _apiService = ApiService();

  /// Requests contacts permission with clear explanation to user
  /// Returns permission result and explanation status
  Future<Map<String, dynamic>> requestContactsPermission({bool showExplanation = true}) async {
    final currentStatus = await Permission.contacts.status;
    
    // If permission is permanently denied, direct user to settings
    if (currentStatus == PermissionStatus.permanentlyDenied) {
      return {
        'granted': false,
        'permanentlyDenied': true,
        'message': 'Contact permission is permanently denied. Please enable it in app settings to sync your contacts and find connections.',
      };
    }
    
    // If showing explanation and not yet requested, return explanation needed
    if (showExplanation && currentStatus == PermissionStatus.denied) {
      return {
        'granted': false,
        'needsExplanation': true,
        'message': 'IrisSync needs access to your contacts to help you find professional connections. Your contact data is encrypted and never shared without your explicit consent.',
      };
    }
    
    final status = await Permission.contacts.request();
    return {
      'granted': status == PermissionStatus.granted,
      'status': status.toString(),
    };
  }

  /// Gets phone contacts with privacy protection
  /// Excludes sensitive fields and validates data before processing
  Future<Map<String, dynamic>> getPhoneContacts() async {
    final permissionResult = await requestContactsPermission();
    if (permissionResult['granted'] != true) {
      return {
        'success': false,
        'contacts': <Contact>[],
        'permissionResult': permissionResult,
      };
    }

    try {
      print('📱 Accessing device contacts for professional sync'); // Safe log - no sensitive data
      final contacts = await cs.ContactsService.getContacts();
      
      // Convert and validate contacts with data minimization
      final convertedContacts = contacts
          .map((contact) => _convertToAppContact(contact))
          .where((contact) => _isValidForSync(contact))
          .toList();
      
      print('📊 Retrieved ${convertedContacts.length} valid contacts for potential sync'); // Safe log - no sensitive data
      
      return {
        'success': true,
        'contacts': convertedContacts,
        'totalCount': convertedContacts.length,
      };
    } catch (e) {
      // Log error without exposing sensitive data
      print('❌ Contact retrieval error: ${e.runtimeType}'); // Safe log - no sensitive data
      return {
        'success': false,
        'contacts': <Contact>[],
        'error': 'Failed to retrieve contacts. Please check permissions.',
      };
    }
  }
  
  /// Validates if contact has minimum required data for sync
  bool _isValidForSync(Contact contact) {
    // Must have either email or phone number
    return (contact.emails.isNotEmpty || contact.phones.isNotEmpty) &&
           contact.displayName.trim().isNotEmpty;
  }

  Contact _convertToAppContact(cs.Contact contact) {
    final emails = contact.emails?.map((email) => email.value ?? '').where((e) => e.isNotEmpty).toList() ?? [];
    final phones = contact.phones?.map((phone) => phone.value ?? '').where((p) => p.isNotEmpty).toList() ?? [];

    return Contact(
      displayName: contact.displayName ?? '',
      givenName: contact.givenName,
      familyName: contact.familyName,
      emails: emails,
      phones: phones,
      company: contact.company,
      jobTitle: contact.jobTitle,
    );
  }

  /// Syncs contacts to server with explicit user consent and data minimization
  /// Requires userConsent=true and limits to essential data fields only
  Future<Map<String, dynamic>> syncContactsToServer(
    List<Contact> contacts, {
    required bool userConsent,
    List<String>? selectedContactIds,
  }) async {
    // CRITICAL: Require explicit user consent
    if (!userConsent) {
      return {
        'success': false,
        'message': 'User consent is required to sync contacts',
        'requiresConsent': true,
      };
    }
    
    // Filter selected contacts if specified
    List<Contact> contactsToSync = selectedContactIds != null
        ? contacts.where((contact) => selectedContactIds.contains(contact.id)).toList()
        : contacts;
    
    // Limit to API sync limit for individual tier
    contactsToSync = contactsToSync.take(ApiConfig.contactSyncLimit).toList();
    
    // Data minimization: Only sync essential fields
    final minimizedContacts = contactsToSync.map((contact) => _minimizeContactData(contact)).toList();
    
    try {
      print('🔐 Syncing ${minimizedContacts.length} contacts with user consent'); // Safe log
      
      final response = await _apiService.post(
        ApiConfig.syncContactsEndpoint,
        data: {
          'contacts': minimizedContacts,
          'userConsent': true,
          'dataMinimization': true,
          'syncTimestamp': DateTime.now().toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        print('✅ Contact sync completed successfully'); // Safe log
        
        return {
          'success': true,
          'syncedCount': data['syncedCount'] ?? 0,
          'matchedCount': data['matchedCount'] ?? 0,
          'unmatchedCount': data['unmatchedCount'] ?? 0,
          'matches': (data['matches'] as List?)?.map((match) => Contact.fromJson(match)).toList() ?? [],
        };
      }

      return {
        'success': false,
        'message': 'Server failed to process contact sync',
      };
    } on DioException catch (e) {
      // Log error without exposing sensitive data
      print('❌ Contact sync error: ${e.response?.statusCode}'); // Safe log
      
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error during contact sync',
        'statusCode': e.response?.statusCode,
      };
    }
  }
  
  /// Minimizes contact data to essential fields only
  Map<String, dynamic> _minimizeContactData(Contact contact) {
    return {
      'displayName': contact.displayName,
      'givenName': contact.givenName,
      'familyName': contact.familyName,
      'emails': contact.emails.take(2).toList(), // Limit to 2 emails max
      'phones': contact.phones.take(2).map((phone) => _normalizePhoneNumber(phone)).toList(), // Limit to 2 phones max
      'company': contact.company,
      // Exclude jobTitle and other potentially sensitive fields
    };
  }

  Future<Map<String, dynamic>> getSyncedContacts() async {
    try {
      final response = await _apiService.get(ApiConfig.getContactsEndpoint);
      
      if (response.statusCode == 200) {
        final data = response.data;
        return {
          'success': true,
          'contacts': (data['contacts'] as List?)?.map((contact) => Contact.fromJson(contact)).toList() ?? [],
          'totalCount': data['totalCount'] ?? 0,
          'matchedCount': data['matchedCount'] ?? 0,
          'unmatchedCount': data['unmatchedCount'] ?? 0,
        };
      }

      return {
        'success': false,
        'message': 'Failed to retrieve contacts',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
  }

  Future<List<Contact>> findMatchedContacts(List<Contact> phoneContacts, List<Contact> syncedContacts) async {
    final matchedContacts = <Contact>[];
    
    for (final phoneContact in phoneContacts) {
      // Check if this contact matches any synced contact
      final match = syncedContacts.firstWhere(
        (syncedContact) => 
          _contactsMatch(phoneContact, syncedContact),
        orElse: () => Contact(displayName: '', emails: [], phones: []),
      );
      
      if (match.displayName.isNotEmpty) {
        matchedContacts.add(phoneContact.copyWith(
          isMatched: true,
          isSynced: true,
        ));
      }
    }
    
    return matchedContacts;
  }

  bool _contactsMatch(Contact phoneContact, Contact syncedContact) {
    // Match by email
    for (final phoneEmail in phoneContact.emails) {
      if (syncedContact.emails.contains(phoneEmail)) {
        return true;
      }
    }
    
    // Match by phone (normalize phone numbers for comparison)
    for (final phoneNumber in phoneContact.phones) {
      final normalizedPhoneNumber = _normalizePhoneNumber(phoneNumber);
      for (final syncedPhone in syncedContact.phones) {
        if (normalizedPhoneNumber == _normalizePhoneNumber(syncedPhone)) {
          return true;
        }
      }
    }
    
    // Match by name (loose matching)
    if (phoneContact.displayName.toLowerCase() == syncedContact.displayName.toLowerCase()) {
      return true;
    }
    
    return false;
  }

  /// Robust phone number normalization with international support
  String _normalizePhoneNumber(String phone) {
    try {
      // Use phone_numbers_parser for robust parsing
      final phoneNumber = PhoneNumber.parse(phone, callerCountry: IsoCode.US);
      return phoneNumber.international.replaceAll(RegExp(r'[^\d+]'), '');
    } catch (e) {
      // Fallback to simple digit extraction if parsing fails
      final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
      
      // Handle US numbers (remove leading 1 if present)
      if (digits.length == 11 && digits.startsWith('1')) {
        return digits.substring(1);
      }
      
      return digits;
    }
  }
}