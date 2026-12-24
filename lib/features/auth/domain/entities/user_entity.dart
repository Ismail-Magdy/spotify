class UserEntity {
  const UserEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
    this.isEmailVerified = false,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;
  final bool isEmailVerified;
}
