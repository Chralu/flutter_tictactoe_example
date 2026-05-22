import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:tictactoe/dependency_injection.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  Logger _logger(BlocBase<dynamic> bloc) => Logger('bloc.${bloc.runtimeType}');

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);

    _logger(bloc).fine('onChange($change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger(bloc).fine('onError()', error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}

void setupLogger() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen(
    (record) => log(
      record.message,
      time: record.time,
      sequenceNumber: record.sequenceNumber,
      level: record.level.value,
      name: record.loggerName,
      zone: record.zone,
      error: record.error,
      stackTrace: record.stackTrace,
    ),
  );
}

Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  setupLogger();

  FlutterError.onError = (details) {
    Logger.root.severe(
      details.exceptionAsString(),
      details.exception,
      details.stack,
    );
  };

  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = const AppBlocObserver();
  await setupDependencies();

  // Add cross-flavor configuration here

  runApp(await builder());
}
