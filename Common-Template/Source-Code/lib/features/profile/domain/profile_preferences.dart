/// Supported display language preferences for Formly profile settings.
enum AppLanguage {
  english('en', 'English', 'English'),
  hindi('hi', 'Hindi', 'हिन्दी'),
  spanish('es', 'Spanish', 'Español'),
  french('fr', 'French', 'Français'),
  tamil('ta', 'Tamil', 'தமிழ்'),
  malayalam('ml', 'Malayalam', 'മലയാളം');

  const AppLanguage(this.code, this.label, this.nativeLabel);

  final String code;
  final String label;
  final String nativeLabel;

  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}

/// Editable local profile metadata stored alongside account preferences.
class ProfileDetails {
  const ProfileDetails({
    this.displayName = '',
    this.email = '',
    this.phone = '',
    this.bio = '',
    this.language = AppLanguage.english,
  });

  final String displayName;
  final String email;
  final String phone;
  final String bio;
  final AppLanguage language;

  ProfileDetails copyWith({
    String? displayName,
    String? email,
    String? phone,
    String? bio,
    AppLanguage? language,
  }) {
    return ProfileDetails(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      language: language ?? this.language,
    );
  }

  Map<String, Object?> toJson() => {
    'displayName': displayName,
    'email': email,
    'phone': phone,
    'bio': bio,
    'language': language.code,
  };

  static ProfileDetails fromJson(Map<Object?, Object?> raw) {
    return ProfileDetails(
      displayName: raw['displayName'] is String
          ? raw['displayName']! as String
          : '',
      email: raw['email'] is String ? raw['email']! as String : '',
      phone: raw['phone'] is String ? raw['phone']! as String : '',
      bio: raw['bio'] is String ? raw['bio']! as String : '',
      language: AppLanguage.fromCode(
        raw['language'] is String ? raw['language']! as String : null,
      ),
    );
  }
}
