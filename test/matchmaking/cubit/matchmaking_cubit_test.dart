import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tictactoe/core/domain/models/failures.dart';
import 'package:tictactoe/core/domain/repositories/network_game_repository.dart';
import 'package:tictactoe/matchmaking/cubit/matchmaking_cubit.dart';
import 'package:tictactoe/tictactoe/tictactoe.dart';

// Mock repository using String types as requested
class MockGameRepository extends Mock
    implements NetworkGameRepository<String, String> {}

void main() {
  group('MatchmakingCubit', () {
    late NetworkGameRepository<String, String> gameRepository;
    late MatchmakingCubit<String, String> cubit;

    setUp(() {
      gameRepository = MockGameRepository();
      cubit = MatchmakingCubit<String, String>(gameRepository);
    });

    tearDown(() async {
      await cubit.close();
    });

    test('initial state is MatchmakingInitial', () {
      expect(cubit.state, isA<MatchmakingInitial>());
    });

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'emits waiting then success when opponent found immediately',
      build: () {
        when(
          () => gameRepository.listPlayersInLobby(any()),
        ).thenAnswer((_) async => ['player1']);
        when(
          () => gameRepository.startGame('player1'),
        ).thenAnswer((_) async => 'game-room-1');
        return cubit;
      },
      act: (cubit) => cubit.findOpponent(),
      expect: () => [
        const MatchmakingWaiting(),
        const MatchmakingSuccess('game-room-1', 'player1', Player.o),
      ],
      verify: (_) {
        verify(() => gameRepository.listPlayersInLobby(any())).called(1);
        verify(() => gameRepository.startGame('player1')).called(1);
        verifyNever(() => gameRepository.joinLobby());
        verifyNever(() => gameRepository.listenForGameInvitations(any()));
      },
    );

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'emits waiting then success when opponent found after joining lobby',
      build: () {
        when(
          () => gameRepository.listPlayersInLobby(any()),
        ).thenAnswer((_) async => []);
        when(() => gameRepository.joinLobby()).thenAnswer((_) async => {});
        when(() => gameRepository.listenForGameInvitations(any())).thenAnswer(
          (_) => Stream.value((room: 'game-room-2', opponent: 'player2')),
        );
        when(() => gameRepository.leaveLobby()).thenAnswer((_) async => {});
        return cubit;
      },
      act: (cubit) => cubit.findOpponent(),
      expect: () => [
        const MatchmakingWaiting(),
        const MatchmakingSuccess('game-room-2', 'player2', Player.x),
      ],
      verify: (_) {
        verify(() => gameRepository.listPlayersInLobby(any())).called(1);
        verify(() => gameRepository.joinLobby()).called(1);
        verify(() => gameRepository.listenForGameInvitations(any())).called(1);
        verify(() => gameRepository.leaveLobby()).called(1);
      },
    );

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'emits waiting then timeout failure when no opponent found',
      build: () {
        cubit = MatchmakingCubit<String, String>(
          gameRepository,
          matchmakingTimeout: const Duration(milliseconds: 100),
        );

        when(
          () => gameRepository.listPlayersInLobby(any()),
        ).thenAnswer((_) async => []);
        when(() => gameRepository.joinLobby()).thenAnswer((_) async => {});
        // Use a delayed stream that takes longer than the timeout (10 seconds)
        when(() => gameRepository.listenForGameInvitations(any())).thenAnswer(
          (_) => Stream<({String room, String opponent})>.periodic(
            const Duration(milliseconds: 150),
            (_) => (room: 'delayed-room', opponent: 'delayed-player'),
          ).take(1),
        );
        return cubit;
      },
      act: (cubit) => cubit.findOpponent(),
      expect: () => [
        const MatchmakingWaiting(),
        predicate<MatchmakingState>(
          (state) =>
              state is MatchmakingFailure && state.failure is TimeoutFailure,
        ),
      ],
      verify: (_) {
        verify(() => gameRepository.listPlayersInLobby(any())).called(1);
        verify(() => gameRepository.joinLobby()).called(1);
        verify(() => gameRepository.listenForGameInvitations(any())).called(1);
      },
    );

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'emits waiting then failure when repository throws error',
      build: () {
        final failure = UnknownFailure(
          'Test repository error',
          Exception('Repository exception'),
          StackTrace.current,
        );
        when(() => gameRepository.listPlayersInLobby(any())).thenThrow(failure);
        return cubit;
      },
      act: (cubit) => cubit.findOpponent(),
      expect: () => [
        const MatchmakingWaiting(),
        predicate<MatchmakingState>(
          (state) =>
              state is MatchmakingFailure &&
              state.failure is UnknownFailure &&
              state.failure.message == 'Test repository error',
        ),
      ],
    );

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'emits initial state when matchmaking is cancelled',
      build: () {
        when(() => gameRepository.leaveLobby()).thenAnswer((_) async => {});
        return cubit;
      },
      seed: MatchmakingWaiting.new,
      act: (cubit) => cubit.cancelMatchmaking(),
      expect: () => [
        const MatchmakingInitial(),
      ],
      verify: (_) {
        verify(() => gameRepository.leaveLobby()).called(1);
      },
    );

    blocTest<MatchmakingCubit<String, String>, MatchmakingState>(
      'handles errors during cancellation gracefully',
      build: () {
        when(
          () => gameRepository.leaveLobby(),
        ).thenThrow(UnknownFailure('Cancel error'));
        return cubit;
      },
      seed: MatchmakingWaiting.new,
      act: (cubit) => cubit.cancelMatchmaking(),
      // When leaveLobby throws, the cubit catches the error and doesn't emit any state
      // This is the current behavior - errors during cancellation are ignored
      expect: () => <MatchmakingState>[],
      verify: (_) {
        verify(() => gameRepository.leaveLobby()).called(1);
      },
    );
  });
}
