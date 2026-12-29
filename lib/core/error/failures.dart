import 'package:equatable/equatable.dart';

/// Pure domain failure hierarchy returned across repository boundaries.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message =
        'No internet connection. Check your connection and try again.',
  ]);
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'The request took too long to respond. Please retry.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([
    super.message =
        'Invalid or missing TMDB API key. Pass --dart-define=TMDB_API_KEY=your_key.',
  ]);
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class ParsingFailure extends Failure {
  const ParsingFailure([
    super.message = 'Received unexpected data from TMDB. Please try again.',
  ]);
}

final class CancelledFailure extends Failure {
  const CancelledFailure([
    super.message = 'Request was cancelled.',
  ]);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something went wrong while loading movies.',
  ]);
}
