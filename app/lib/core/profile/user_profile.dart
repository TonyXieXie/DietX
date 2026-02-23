class UserProfile {
  const UserProfile({
    required this.gender,
    required this.heightCm,
    required this.weightKg,
  });

  final String gender;
  final int heightCm;
  final double weightKg;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      gender: json['gender'] as String? ?? '',
      heightCm: (json['height_cm'] as num?)?.toInt() ?? 0,
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'height_cm': heightCm,
        'weight_kg': weightKg,
      };
}

class ProfileStatus {
  const ProfileStatus({
    required this.isComplete,
    required this.profile,
  });

  final bool isComplete;
  final UserProfile? profile;

  factory ProfileStatus.fromJson(Map<String, dynamic> json) {
    final profileJson = json['profile'];
    return ProfileStatus(
      isComplete: json['is_complete'] as bool? ?? false,
      profile: profileJson is Map<String, dynamic>
          ? UserProfile.fromJson(profileJson)
          : null,
    );
  }
}

