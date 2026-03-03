class UserProfile {
  final String name;
  final String email;

  UserProfile({required this.name, required this.email});

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      name: (data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
    );
  }
}