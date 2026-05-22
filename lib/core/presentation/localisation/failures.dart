import 'package:flutter/widgets.dart';
import 'package:tictactoe/core/core.dart';
import 'package:tictactoe/l10n/l10n.dart';

extension FailuresX on BuildContext {
  String localize(Failure failure) {
    final localizations = AppLocalizations.of(this);

    return switch (failure) {
      UnknownFailure() => localizations.failureUnknown,
      TimeoutFailure() => localizations.failureTimeout,
    };
  }
}
