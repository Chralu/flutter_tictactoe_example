import 'dart:async';

import 'package:tictactoe/core/domain/models/failures.dart';

/// Ensures [action] can only throw domain [Failure]
/// instances.
Future<V> guard<V>(
  Future<V> Function() action,
  String Function() failureMessage,
) async {
  try {
    return await action();
  } on Failure {
    rethrow;
  } on TimeoutException catch (e, stack) {
    throw TimeoutFailure(failureMessage(), e, stack);
  } on Exception catch (e, stack) {
    throw UnknownFailure(failureMessage(), e, stack);
  }
}

/// Ensures [action] can only throw domain [Failure]
/// instances.
Stream<V> streamGuard<V>(
  Stream<V> Function() action,
  String Function() failureMessage,
) async* {
  try {
    yield* action();
  } on Failure {
    rethrow;
  } on TimeoutException catch (e, stack) {
    throw TimeoutFailure(failureMessage(), e, stack);
  } on Exception catch (e, stack) {
    throw UnknownFailure(failureMessage(), e, stack);
  }
}
