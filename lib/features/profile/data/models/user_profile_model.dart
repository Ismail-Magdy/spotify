import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.uid,
    required super.fullName,
    required super.email,
    super.photoUrl,
    super.followers,
    super.following,
  });

  /// Merges the Firestore `Users/{uid}` document over the Firebase Auth
  /// values; any missing field falls back to them.
  factory UserProfileModel.fromSources({
    required String uid,
    required String? authName,
    required String? authEmail,
    required String? authPhotoUrl,
    Map<String, dynamic>? document,
  }) {
    String? text(String key) {
      final value = document?[key];
      return value is String && value.trim().isNotEmpty ? value : null;
    }

    int count(String key) {
      final value = document?[key];
      return value is num ? value.toInt() : 0;
    }

    final email = text("email") ?? authEmail ?? "";
    return UserProfileModel(
      uid: uid,
      fullName:
          text("full_name") ??
          (authName?.trim().isNotEmpty == true ? authName! : null) ??
          email.split("@").first,
      email: email,
      photoUrl: text("photo_url") ?? authPhotoUrl,
      followers: count("followers"),
      following: count("following"),
    );
  }
}
