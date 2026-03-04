import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../services/contact_service.dart';
import '../config/api_config.dart';

enum ContactSyncState {
  initial,
  loading,
  permissionRequired,
  contactsLoaded,
  syncing,
  synced,
  error,
}

class ContactProvider extends ChangeNotifier {
  final ContactService _contactService = ContactService();
  
  ContactSyncState _state = ContactSyncState.initial;
  List<Contact> _phoneContacts = [];
  List<Contact> _syncedContacts = [];
  List<Contact> _matchedContacts = [];
  List<Contact> _unmatchedContacts = [];
  String? _errorMessage;
  bool _isLoading = false;
  
  // Sync statistics
  int _syncedCount = 0;
  int _matchedCount = 0;
  int _unmatchedCount = 0;
  int _totalContactsCount = 0;

  // Getters
  ContactSyncState get state => _state;
  List<Contact> get phoneContacts => _phoneContacts;
  List<Contact> get syncedContacts => _syncedContacts;
  List<Contact> get matchedContacts => _matchedContacts;
  List<Contact> get unmatchedContacts => _unmatchedContacts;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  
  int get syncedCount => _syncedCount;
  int get matchedCount => _matchedCount;
  int get unmatchedCount => _unmatchedCount;
  int get totalContactsCount => _totalContactsCount;
  bool get hasContactsToSync => _phoneContacts.isNotEmpty;
  bool get reachedSyncLimit => _phoneContacts.length > ApiConfig.contactSyncLimit;
  int get contactsToSyncCount => _phoneContacts.length > ApiConfig.contactSyncLimit
      ? ApiConfig.contactSyncLimit
      : _phoneContacts.length;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _setState(ContactSyncState state) {
    _state = state;
    notifyListeners();
  }

  Future<bool> requestContactsPermission() async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _contactService.requestContactsPermission();
      
      if (result['granted'] == true) {
        await loadPhoneContacts();
        return true;
      } else {
        _setState(ContactSyncState.permissionRequired);
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to request permission: $e');
      _setState(ContactSyncState.error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPhoneContacts() async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _contactService.getPhoneContacts();
      if (result['success'] == true) {
        _phoneContacts = result['contacts'] as List<Contact>;
        _totalContactsCount = _phoneContacts.length;
        _setState(ContactSyncState.contactsLoaded);
      } else {
        _setError(result['error'] ?? 'Failed to load contacts');
        _setState(ContactSyncState.error);
      }
    } catch (e) {
      _setError('Failed to load contacts: $e');
      _setState(ContactSyncState.error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> syncContactsToServer({required bool userConsent}) async {
    if (_phoneContacts.isEmpty) {
      _setError('No contacts to sync');
      return false;
    }
    
    if (!userConsent) {
      _setError('User consent is required to sync contacts');
      return false;
    }

    _setLoading(true);
    _setError(null);
    _setState(ContactSyncState.syncing);

    try {
      final result = await _contactService.syncContactsToServer(
        _phoneContacts, 
        userConsent: userConsent,
      );
      
      if (result['success']) {
        _syncedCount = result['syncedCount'] ?? 0;
        _matchedCount = result['matchedCount'] ?? 0;
        _unmatchedCount = result['unmatchedCount'] ?? 0;
        
        final matches = result['matches'] as List<Contact>? ?? [];
        _matchedContacts = matches;
        
        // Update phone contacts to mark which ones were matched
        _phoneContacts = _phoneContacts.map((contact) {
          final isMatched = matches.any((match) => 
            _contactsMatch(contact, match));
          return contact.copyWith(
            isMatched: isMatched,
            isSynced: true,
          );
        }).toList();
        
        // Separate matched and unmatched contacts
        _unmatchedContacts = _phoneContacts
            .where((contact) => !contact.isMatched)
            .toList();

        _setState(ContactSyncState.synced);
        return true;
      } else {
        _setError(result['message'] ?? 'Sync failed');
        _setState(ContactSyncState.error);
        return false;
      }
    } catch (e) {
      _setError('Failed to sync contacts: $e');
      _setState(ContactSyncState.error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadSyncedContacts() async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _contactService.getSyncedContacts();
      
      if (result['success']) {
        _syncedContacts = result['contacts'] ?? [];
        _syncedCount = result['totalCount'] ?? 0;
        _matchedCount = result['matchedCount'] ?? 0;
        _unmatchedCount = result['unmatchedCount'] ?? 0;
      } else {
        _setError(result['message'] ?? 'Failed to load synced contacts');
      }
    } catch (e) {
      _setError('Failed to load synced contacts: $e');
    } finally {
      _setLoading(false);
    }
  }

  bool _contactsMatch(Contact contact1, Contact contact2) {
    // Match by email
    for (final email1 in contact1.emails) {
      if (contact2.emails.contains(email1)) {
        return true;
      }
    }
    
    // Match by phone
    for (final phone1 in contact1.phones) {
      final normalizedPhone1 = _normalizePhoneNumber(phone1);
      for (final phone2 in contact2.phones) {
        if (normalizedPhone1 == _normalizePhoneNumber(phone2)) {
          return true;
        }
      }
    }
    
    // Match by name
    if (contact1.displayName.toLowerCase() == contact2.displayName.toLowerCase()) {
      return true;
    }
    
    return false;
  }

  String _normalizePhoneNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 11 && digits.startsWith('1')) {
      return digits.substring(1);
    }
    return digits;
  }

  void clearError() {
    _setError(null);
  }

  void reset() {
    _state = ContactSyncState.initial;
    _phoneContacts.clear();
    _syncedContacts.clear();
    _matchedContacts.clear();
    _unmatchedContacts.clear();
    _errorMessage = null;
    _isLoading = false;
    _syncedCount = 0;
    _matchedCount = 0;
    _unmatchedCount = 0;
    _totalContactsCount = 0;
    notifyListeners();
  }
}