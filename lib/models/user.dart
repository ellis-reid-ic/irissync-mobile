enum VerificationStatus {
  verified,
  stale,
  unverified,
}

class User {
  final String id;
  final String firstName;
  final String lastName;
  final String title;
  final String company;
  final String corporateEmail;
  final String personalEmail;
  final String cellPhone;
  final VerificationStatus verificationStatus;
  final DateTime? emailVerifiedAt;
  final DateTime? phoneVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.title,
    required this.company,
    required this.corporateEmail,
    required this.personalEmail,
    required this.cellPhone,
    required this.verificationStatus,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      title: json['title'] ?? '',
      company: json['company'] ?? '',
      corporateEmail: json['corporateEmail'] ?? '',
      personalEmail: json['personalEmail'] ?? '',
      cellPhone: json['cellPhone'] ?? '',
      verificationStatus: _parseVerificationStatus(json['verificationStatus']),
      emailVerifiedAt: json['emailVerifiedAt'] != null
          ? DateTime.parse(json['emailVerifiedAt'])
          : null,
      phoneVerifiedAt: json['phoneVerifiedAt'] != null
          ? DateTime.parse(json['phoneVerifiedAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'title': title,
      'company': company,
      'corporateEmail': corporateEmail,
      'personalEmail': personalEmail,
      'cellPhone': cellPhone,
      'verificationStatus': verificationStatus.name,
      'emailVerifiedAt': emailVerifiedAt?.toIso8601String(),
      'phoneVerifiedAt': phoneVerifiedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? title,
    String? company,
    String? corporateEmail,
    String? personalEmail,
    String? cellPhone,
    VerificationStatus? verificationStatus,
    DateTime? emailVerifiedAt,
    DateTime? phoneVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      title: title ?? this.title,
      company: company ?? this.company,
      corporateEmail: corporateEmail ?? this.corporateEmail,
      personalEmail: personalEmail ?? this.personalEmail,
      cellPhone: cellPhone ?? this.cellPhone,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static VerificationStatus _parseVerificationStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'verified':
        return VerificationStatus.verified;
      case 'stale':
        return VerificationStatus.stale;
      default:
        return VerificationStatus.unverified;
    }
  }
}