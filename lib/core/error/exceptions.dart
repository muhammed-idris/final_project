/// Data-layer exceptions converted into domain [Failure] types at the repository.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

final class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'Request timed out. Please try again.',
  ]);
}

final class ServerException extends AppException {
  const ServerException({
    required String message,
    this.statusCode,
  }) : super(message);

  final int? statusCode;
}

final class MissingApiKeyException extends AppException {
  const MissingApiKeyException([
    super.message =
        'TMDB API key is missing. Run the app with --dart-define=TMDB_API_KEY=your_key.',
  ]);
}

final class RequestCancelledException extends AppException {
  const RequestCancelledException([
    super.message = 'Request was cancelled.',
  ]);
}

final class ParsingException extends AppException {
  const ParsingException([
    super.message = 'Unable to read movie data from the server response.',
  ]);
}
