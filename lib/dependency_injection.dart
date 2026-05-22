import 'package:get_it/get_it.dart';
import 'package:tictactoe/core/domain/repositories/network_game_repository.dart';
import 'package:tictactoe/core/infrastructure/repositories/nostr_game_repository_impl.dart';
import 'package:tictactoe/core/infrastructure/services/nostr_key_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Initialize Nostr keys and configuration
  final config = await NostrKeyService.initializeKeys();

  // Register NetworkGameRepository as a singleton
  getIt.registerSingleton<NetworkGameRepository<dynamic, dynamic>>(
    NostrGameRepositoryImpl(
      relayUrl: config.relayUrl,
      pubKey: config.pubKey,
      privKey: config.privKey,
    ),
  );
}
