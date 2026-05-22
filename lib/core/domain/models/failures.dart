/// Base class for all domain errors
sealed class Failure implements Exception {
  const Failure(this.message, [this.origin, this.stack]);
  final String message;
  final Exception? origin;
  final StackTrace? stack;

  @override
  String toString() => 'Failure: $message';
}

class UnknownFailure extends Failure {
  UnknownFailure(super.message, [super.origin, super.stack]);
}

class TimeoutFailure extends Failure {
  TimeoutFailure(super.message, [super.origin, super.stack]);
}
