import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:tictactoe/tictactoe/domain/models/player.dart';
import 'package:tictactoe/tictactoe/domain/models/tictactoe_board.dart';
import 'package:tictactoe/tictactoe/domain/strategies/player_strategy.dart';

enum GameStatus { pause, ongoing, xWins, oWins, draw }

@immutable
class TicTacToeState extends Equatable {
  const TicTacToeState({
    required this.xPlayer,
    required this.oPlayer,
    required this.board,
    this.currentPlayer = Player.x,
    this.status = GameStatus.pause,
    this.movesCount = 0,
  });

  final TicTacToeBoard board;
  final Player currentPlayer;
  final PlayerStrategy xPlayer;
  final PlayerStrategy oPlayer;
  final GameStatus status;
  final int movesCount;

  TicTacToeState copyWith({
    TicTacToeBoard? board,
    Player? currentPlayer,
    GameStatus? status,
    int? movesCount,
  }) {
    return TicTacToeState(
      oPlayer: oPlayer,
      xPlayer: xPlayer,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      status: status ?? this.status,
      movesCount: movesCount ?? this.movesCount,
    );
  }

  @override
  List<Object?> get props => [board, currentPlayer, status, movesCount];

  PlayerStrategy get currentPlayerStrategy => switch (currentPlayer) {
    Player.x => xPlayer,
    Player.o => oPlayer,
  };
}
