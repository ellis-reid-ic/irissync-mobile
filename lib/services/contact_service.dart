import 'package:contacts_service/contacts_service.dart' as cs;
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import '../models/contact.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class ContactService {
  final ApiService _apiService = ApiService();

  Future<bool> requestContactsPermission() async {
    final status = await Permission.contacts.request();
    return status == PermissionStatus.granted;
  }

  Future<List<Contact>> getPhoneContacts() async {
    final hasPermission = await requestContactsPermission();
    if (!hasPermission) {
      throw Exception('Contacts permission denied');
    }

    try {
      final contacts = await cs.ContactsService.getContacts();
      return contacts.map((contact) => _convertToAppContact(contact)).toList();
    } catch (e) {
      throw Exception('Failed to retrieve contacts: $e');
    }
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

  Future<Map<String, dynamic>> syncContactsToServer(List<Contact> contacts) async {
    // Limit to 2000 contacts for individual tier
    final contactsToSync = contacts.take(ApiConfig.contactSyncLimit).toList();
    
    try {
      final response = await _apiService.post(
        ApiConfig.syncContactsEndpoint,
        data: {
          'contacts': contactsToSync.map((contact) => contact.toJson()).toList(),
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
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
        'message': 'Failed to sync contacts',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? 'Network error occurred',
      };
    }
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

  String _normalizePhoneNumber(String phone) {
    // Remove all non-digit characters and normalize
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Handle US numbers (remove leading 1 if present)
    if (digits.length == 11 && digits.startsWith('1')) {
      return digits.substring(1);
    }
    
    return digits;
  }
}