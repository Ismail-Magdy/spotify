import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/use_cases/register_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/resend_verification_email_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_with_google_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_out_usecase.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required RegisterUsecase registerUsecase,
    required SignInUsecase signInUsecase,
    required SignInWithGoogleUsecase signInWithGoogleUsecase,
    required ResendVerificationEmailUsecase resendVerificationEmailUsecase,
    required SignOutUsecase signOutUsecase,
  }) : _registerUsecase = registerUsecase,
       _signInUsecase = signInUsecase,
       _signInWithGoogleUsecase = signInWithGoogleUsecase,
       _resendVerificationEmailUsecase = resendVerificationEmailUsecase,
       _signOutUsecase = signOutUsecase,
       super(const AuthInitial());

  final RegisterUsecase _registerUsecase;
  final SignInUsecase _signInUsecase;
  final SignInWithGoogleUsecase _signInWithGoogleUsecase;
  final ResendVerificationEmailUsecase _resendVerificationEmailUsecase;
  final SignOutUsecase _signOutUsecase;

  /// Ignores repeated taps while a request is already running.
  bool get _isBusy => state is AuthLoading;

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (_isBusy) return;
    emit(const AuthLoading(AuthMethod.email));

    final result = await _registerUsecase(
      fullName: fullName,
      email: email,
      password: password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthRegistered(user.email)),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    if (_isBusy) return;
    emit(const AuthLoading(AuthMethod.email));

    final result = await _signInUsecase(email: email, password: password);
    result.fold(
      (failure) => emit(
        failure is EmailNotVerifiedFailure
            ? AuthEmailNotVerified(email)
            : AuthError(failure.message),
      ),
      (user) => emit(AuthSignedIn(user)),
    );
  }

  Future<void> signInWithGoogle() async {
    if (_isBusy) return;
    emit(const AuthLoading(AuthMethod.google));

    final result = await _signInWithGoogleUsecase();
    result.fold(
      // Closing the account picker isn't an error: just go back to idle.
      (failure) => emit(
        failure is CancelledFailure
            ? const AuthInitial()
            : AuthError(failure.message),
      ),
      (user) => emit(AuthSignedIn(user)),
    );
  }

  Future<void> resendVerificationEmail({
    required String email,
    required String password,
  }) async {
    if (_isBusy) return;
    emit(const AuthLoading(AuthMethod.email));

    final result = await _resendVerificationEmailUsecase(
      email: email,
      password: password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(AuthVerificationEmailSent(email)),
    );
  }

  Future<void> signOut() async {
    final result = await _signOutUsecase();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthSignedOut()),
    );
  }

  /// A request can outlive its screen: drop results that arrive after the
  /// cubit was closed instead of throwing a StateError.
  @override
  void emit(AuthState state) {
    if (!isClosed) super.emit(state);
  }
}
