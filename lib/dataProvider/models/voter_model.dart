
class VoterModel {
  final String cnic;
  final String email;
  final String name;
  final String role;

  VoterModel({
    required this.email,
    required this.name,
    required this.cnic,
    required this.role,
  });

  factory VoterModel.fromJson(Map<String, dynamic> json) {
    return VoterModel(
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      cnic: json['cnic'] ?? '',
      role: json['role'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'cnic': cnic,
      'role': role,
    };
  }
}