abstract class Failure {
  const Failure(this.message);

  final String message;
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class OfflineFailure extends Failure {
  const OfflineFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Valid credentials, but the email address hasn't been verified yet.
class EmailNotVerifiedFailure extends Failure {
  const EmailNotVerifiedFailure(super.message);
}

/// The user dismissed the flow (e.g. closed the Google account picker).
/// Not an error: the UI should go back to idle without showing a message.
class CancelledFailure extends Failure {
  const CancelledFailure(super.message);
}
