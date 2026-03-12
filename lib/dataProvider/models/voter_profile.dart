
class VoterProfile {
  final String cnic;
  final String email;
  final String name;
  final String role;
  final String profileImageUrl;

  VoterProfile({
    required this.email,
    required this.name,
    required this.cnic,
    required this.role,
    required this.profileImageUrl,
  });

  factory VoterProfile.fromJson(Map<String, dynamic> json) {
    return VoterProfile(
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      cnic: json['cnic'] ?? '',
      role: json['role'] ?? '',
        profileImageUrl: json['profileImageUrl'] ?? ''
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'cnic': cnic,
      'role': role,
      'profileImageUrl': profileImageUrl,
    };
  }
}