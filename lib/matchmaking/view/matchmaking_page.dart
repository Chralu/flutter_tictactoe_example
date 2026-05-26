import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tictactoe/core/core.dart';
import 'package:tictactoe/dependency_injection.dart';
import 'package:tictactoe/l10n/l10n.dart';
import 'package:tictactoe/matchmaking/cubit/matchmaking_cubit.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

class MatchmakingPage extends StatelessWidget {
  const MatchmakingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = MatchmakingCubit(
          getIt<NetworkGameRepository<dynamic, dynamic>>(),
        );
        unawaited(cubit.findOpponent());
        return cubit;
      },
      child: const MatchmakingView(),
    );
  }
}

class MatchmakingView extends StatelessWidget {
  const MatchmakingView({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.findOpponent),
      ),
      body: Center(
        child:
            BlocBuilder<MatchmakingCubit<dynamic, dynamic>, MatchmakingState>(
              builder: (context, state) {
                if (state is MatchmakingInitial) {
                  return const _InitialView();
                } else if (state is MatchmakingWaiting) {
                  return const _WaitingView();
                } else if (state is MatchmakingSuccess) {
                  return _SuccessView(
                    gameId: state.gameId,
                    opponent: state.opponent,
                    opponentTeam: state.opponentTeam,
                  );
                } else if (state is MatchmakingFailure) {
                  return _FailureView(error: context.localize(state.failure));
                }
                return const _InitialView();
              },
            ),
      ),
    );
  }
}

class _InitialView extends StatelessWidget {
  const _InitialView();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(context.l10n.initializingMatchmaking),
      ],
    );
  }
}

class _WaitingView extends StatelessWidget {
  const _WaitingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(context.l10n.waitingForOpponent),
      ],
    );
  }
}

class _SuccessView<GameRoom, PlayerId> extends StatelessWidget {
  const _SuccessView({
    required this.gameId,
    required this.opponent,
    required this.opponentTeam,
  });
  final GameRoom gameId;
  final PlayerId opponent;
  final Player opponentTeam;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final networkLocalPlayerStrategy =
          NetworkLocalPlayerStrategy<dynamic, dynamic>(
            gameRepository: getIt(),
            gameId: gameId,
          );
      final networkRemotePlayerStrategy =
          NetworkRemotePlayerStrategy<dynamic, dynamic>(
            gameRepository: getIt(),
            gameId: gameId,
            player: opponent,
          );

      final isXLocal = opponentTeam == Player.o;
      unawaited(
        Navigator.of(context).pushReplacement(
          TicTacToeRouteBuilders.circleClip<void>(
            builder: (context) => TicTacToePage(
              xPlayerStrategy: isXLocal
                  ? networkLocalPlayerStrategy
                  : networkRemotePlayerStrategy,
              oPlayerStrategy: isXLocal
                  ? networkRemotePlayerStrategy
                  : networkLocalPlayerStrategy,
            ),
          ),
        ),
      );
    });

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(context.l10n.opponentFound),
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 48),
        const SizedBox(height: 20),
        Text('${context.l10n.matchmakingFailed}: $error'),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            unawaited(
              context.read<MatchmakingCubit<dynamic, dynamic>>().findOpponent(),
            );
          },
          child: Text(localizations.retry),
        ),
      ],
    );
  }
}
