class PhoneNumber {
  final String? id;
  final String phoneNumber;
  final String displayName;
  final String category;
  final int spamScore;
  final bool isSpam;
  final int reportCount;
  final BusinessProfile? business;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PhoneNumber({
    this.id,
    required this.phoneNumber,
    required this.displayName,
    required this.category,
    required this.spamScore,
    required this.isSpam,
    this.reportCount = 0,
    this.business,
    this.createdAt,
    this.updatedAt,
  });

  factory PhoneNumber.fromJson(Map<String, dynamic> json) {
    return PhoneNumber(
      id: json['id'],
      phoneNumber: json['phoneNumber'] ?? json['number'],
      displayName: json['displayName'] ?? 'Unknown',
      category: json['category'] ?? 'General',
      spamScore: json['spamScore'] ?? 0,
      isSpam: json['isSpam'] ?? false,
      reportCount: json['reportCount'] ?? 0,
      business: json['business'] != null ? BusinessProfile.fromJson(json['business']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'category': category,
      'spamScore': spamScore,
      'isSpam': isSpam,
      'reportCount': reportCount,
    };
  }
}

class BusinessProfile {
  final String name;
  final String category;
  final bool isVerified;
  final String? website;

  BusinessProfile({
    required this.name,
    required this.category,
    required this.isVerified,
    this.website,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      name: json['businessName'] ?? json['name'],
      category: json['category'],
      isVerified: json['isVerified'] ?? false,
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessName': name,
      'category': category,
      'isVerified': isVerified,
      'website': website,
    };
  }
}
