import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spotify/core/errors/exceptions.dart';
import 'package:spotify/features/profile/data/models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> getProfile();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firebaseFirestore,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;

  static const String _usersCollection = "Users";

  @override
  Future<UserProfileModel> getProfile() async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw const ServerException("No signed-in user.");

    Map<String, dynamic>? document;
    try {
      final snapshot = await firebaseFirestore
          .collection(_usersCollection)
          .doc(user.uid)
          .get();
      document = snapshot.data();
    } on FirebaseException {
      // Offline or blocked by rules: Firebase Auth still has the basics.
      document = null;
    }

    return UserProfileModel.fromSources(
      uid: user.uid,
      authName: user.displayName,
      authEmail: user.email,
      authPhotoUrl: user.photoURL,
      document: document,
    );
  }
}
