import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotify/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<UserModel> signIn({required String email, required String password});

  Future<UserModel> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firebaseFirestore;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firebaseFirestore,
    required this.googleSignIn,
  });

  static const String _usersCollection = "Users";
  static const String _googleProviderId = "google.com";

  /// google_sign_in v7 must be initialized once before any other call.
  Future<void>? _googleSignInInitialization;

  DocumentReference<MapType> _userDocument(String uid) {
    return firebaseFirestore.collection(_usersCollection).doc(uid);
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = _requireUser(credential);

    try {
      await user.updateDisplayName(fullName);
      final userModel = UserModel.fromFirebaseUser(user, fullName: fullName);
      await _userDocument(user.uid).set({
        ...userModel.toMap(),
        "provider": "password",
        "created_at": FieldValue.serverTimestamp(),
      });
      return userModel;
    } catch (_) {
      // Roll back: otherwise the email stays taken by an account without a
      // profile, and every retry fails with 'email-already-in-use'.
      await _quietly(user.delete);
      rethrow;
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return UserModel.fromFirebaseUser(_requireUser(credential));
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    await _ensureGoogleSignInInitialized();
    final account = await googleSignIn.authenticate();

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'Google returned no ID token.',
      );
    }

    final credential = await firebaseAuth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    final user = _requireUser(credential);
    final userModel = UserModel.fromFirebaseUser(user);
    final isNewUser = credential.additionalUserInfo?.isNewUser ?? false;

    try {
      // Upsert: keeps name and photo in sync with the Google account, and
      // only stamps created_at on the first login.
      await _userDocument(user.uid).set({
        ...userModel.toMap(),
        "provider": "google",
        if (isNewUser) "created_at": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Don't leave a session behind for a sign-in reported as failed.
      await _quietly(signOut);
      rethrow;
    }
    return userModel;
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw StateError('No signed-in user to verify.');
    await user.sendEmailVerification();
  }

  @override
  Future<void> signOut() async {
    final isGoogleUser =
        firebaseAuth.currentUser?.providerData.any(
          (info) => info.providerId == _googleProviderId,
        ) ??
        false;

    await firebaseAuth.signOut();

    if (isGoogleUser) {
      // Also forget the Google account, so the picker shows up next time.
      await _ensureGoogleSignInInitialized();
      await googleSignIn.signOut();
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    // The first event arrives once Firebase has restored the saved session.
    final user = await firebaseAuth.authStateChanges().first;
    return user == null ? null : UserModel.fromFirebaseUser(user);
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    try {
      await (_googleSignInInitialization ??= googleSignIn.initialize());
    } catch (_) {
      _googleSignInInitialization = null; // Allow a retry on the next tap.
      rethrow;
    }
  }

  User _requireUser(UserCredential credential) {
    final user = credential.user;
    if (user == null) throw StateError('Firebase returned no user.');
    return user;
  }

  /// Runs a best-effort cleanup step without hiding the error being handled.
  Future<void> _quietly(Future<void> Function() cleanup) async {
    try {
      await cleanup();
    } catch (_) {
      // The original error is the one worth reporting.
    }
  }
}
