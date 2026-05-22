import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logging/logging.dart';
import 'package:nostr/nostr.dart';

class NostrConfig {
  const NostrConfig({
    required this.relayUrl,
    required this.pubKey,
    required this.privKey,
  });
  final String relayUrl;
  final String pubKey;
  final String privKey;
}

class NostrKeyService {
  static const _storage = FlutterSecureStorage();
  static const _pubKeyKey = 'nostr_pub_key';
  static const _privKeyKey = 'nostr_priv_key';

  static final Logger _logger = Logger('services.nostr_key');

  static Future<({String pubKey, String privKey})> _initKeys() async {
    // Check if keys already exist
    final hasPubKey = await _storage.containsKey(key: _pubKeyKey);
    final hasPrivKey = await _storage.containsKey(key: _privKeyKey);

    if (!hasPubKey || !hasPrivKey) {
      // Generate new key pair using Keychain.generate()
      final keyChain = Keychain.generate();
      final privateKey = keyChain.private;
      final publicKey = keyChain.public;

      // Store keys securely
      await _storage.write(key: _pubKeyKey, value: publicKey);
      await _storage.write(key: _privKeyKey, value: privateKey);
      return (privKey: privateKey, pubKey: publicKey);
    }
    return (
      privKey: await _storage.read(key: _privKeyKey) ?? '',
      pubKey: await _storage.read(key: _pubKeyKey) ?? '',
    );
  }

  static Future<NostrConfig> initializeKeys() async {
    final (:pubKey, :privKey) = await _initKeys();
    _logger.info('PubKey : $pubKey');
    return NostrConfig(
      // relayUrl: 'wss://relay.damus.io',
      relayUrl: 'wss://relay.primal.net',
      // relayUrl: 'wss://nos.lol',
      pubKey: pubKey,
      privKey: privKey,
    );
  }

  static Future<void> clearKeys() async {
    await _storage.delete(key: _pubKeyKey);
    await _storage.delete(key: _privKeyKey);
  }
}
