import 'package:firebase_auth/firebase_auth.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';

typedef MapType = Map<String, dynamic>;

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.fullName,
    required super.email,
    super.photoUrl,
    super.isEmailVerified,
  });

  /// [fullName] takes precedence over the Auth display name, which may not
  /// be updated locally yet right after registration.
  factory UserModel.fromFirebaseUser(User user, {String? fullName}) {
    return UserModel(
      uid: user.uid,
      fullName: fullName ?? user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      isEmailVerified: user.emailVerified,
    );
  }

  /// Profile fields of the `Users/{uid}` Firestore document.
  MapType toMap() {
    return {
      "uid": uid,
      "full_name": fullName,
      "email": email,
      "photo_url": photoUrl,
    };
  }
}
