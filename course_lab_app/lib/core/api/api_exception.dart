sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No internet connection or request timed out.']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Session expired. Please sign in again.']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Requested resource was not found.']);
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, [String? message])
      : super(message ?? 'Server error ($statusCode).');
  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}

final class ClientRequestException extends ApiException {
  const ClientRequestException(this.statusCode, [String? message])
      : super(message ?? 'Request rejected ($statusCode).');
  final int statusCode;
}
