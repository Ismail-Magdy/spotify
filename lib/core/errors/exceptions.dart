/// Thrown by remote data sources when the server answers with an error or
/// with data that can't be used. Repositories turn it into a [Failure].
class ServerException implements Exception {
  const ServerException([this.message]);

  final String? message;
}
