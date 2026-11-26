class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.photoUrl,
  });

  UserModel copyWith({
    String? fullName,
    String? email,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'photoUrl': photoUrl,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        fullName: json['fullName'] ?? '',
        email: json['email'] ?? '',
        photoUrl: json['photoUrl'] as String?,
      );
}
