class UserProfileEntity {
  const UserProfileEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
    this.followers = 0,
    this.following = 0,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;
  final int followers;
  final int following;
}
