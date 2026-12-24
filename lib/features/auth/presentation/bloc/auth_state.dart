part of 'auth_cubit.dart';

/// Which button started the current request, so only it shows a spinner.
enum AuthMethod { email, google }

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading(this.method);

  final AuthMethod method;
}

/// The account exists and a verification link was sent; the user has to
/// verify the email before signing in.
final class AuthRegistered extends AuthState {
  const AuthRegistered(this.email);

  final String email;
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);

  final UserEntity user;
}

/// The credentials were valid, but access is denied until the email is
/// verified. The user has already been signed out.
final class AuthEmailNotVerified extends AuthState {
  const AuthEmailNotVerified(this.email);

  final String email;
}

final class AuthVerificationEmailSent extends AuthState {
  const AuthVerificationEmailSent(this.email);

  final String email;
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

final class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;
}
