class Contact {
  final String? id;
  final String displayName;
  final String? givenName;
  final String? familyName;
  final List<String> emails;
  final List<String> phones;
  final String? company;
  final String? jobTitle;
  final bool isMatched;
  final bool isSynced;

  Contact({
    this.id,
    required this.displayName,
    this.givenName,
    this.familyName,
    required this.emails,
    required this.phones,
    this.company,
    this.jobTitle,
    this.isMatched = false,
    this.isSynced = false,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      displayName: json['displayName'] ?? '',
      givenName: json['givenName'],
      familyName: json['familyName'],
      emails: List<String>.from(json['emails'] ?? []),
      phones: List<String>.from(json['phones'] ?? []),
      company: json['company'],
      jobTitle: json['jobTitle'],
      isMatched: json['isMatched'] ?? false,
      isSynced: json['isSynced'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'givenName': givenName,
      'familyName': familyName,
      'emails': emails,
      'phones': phones,
      'company': company,
      'jobTitle': jobTitle,
      'isMatched': isMatched,
      'isSynced': isSynced,
    };
  }

  Contact copyWith({
    String? id,
    String? displayName,
    String? givenName,
    String? familyName,
    List<String>? emails,
    List<String>? phones,
    String? company,
    String? jobTitle,
    bool? isMatched,
    bool? isSynced,
  }) {
    return Contact(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      emails: emails ?? this.emails,
      phones: phones ?? this.phones,
      company: company ?? this.company,
      jobTitle: jobTitle ?? this.jobTitle,
      isMatched: isMatched ?? this.isMatched,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  String get primaryEmail => emails.isNotEmpty ? emails.first : '';
  String get primaryPhone => phones.isNotEmpty ? phones.first : '';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contact &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          displayName == other.displayName &&
          primaryEmail == other.primaryEmail;

  @override
  int get hashCode => id.hashCode ^ displayName.hashCode ^ primaryEmail.hashCode;
}