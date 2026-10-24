import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A tiny key-value store for secrets.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

/// Android Keystore-backed storage.
class SecureSecretStore implements SecretStore {
  SecureSecretStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String? value) {
    if (value == null || value.isEmpty) return _storage.delete(key: key);
    return _storage.write(key: key, value: value);
  }
}

/// In-memory store for tests and goldens.
class MemorySecretStore implements SecretStore {
  MemorySecretStore([Map<String, String>? values]) : _values = {...?values};

  final Map<String, String> _values;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null || value.isEmpty) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}

/// The two things you give him: your ElevenLabs key and his voice id.
class SettingsRepository {
  SettingsRepository(this._store);

  final SecretStore _store;

  static const _apiKey = 'elevenlabs_api_key';
  static const _voiceId = 'tyler_voice_id';
  static const _askedExact = 'asked_exact_alarms';

  /// Read at call time only. Never cache, never log.
  Future<String?> apiKey() => _store.read(_apiKey);
  Future<void> setApiKey(String? value) => _store.write(_apiKey, value?.trim());

  Future<String?> voiceId() => _store.read(_voiceId);
  Future<void> setVoiceId(String? value) =>
      _store.write(_voiceId, value?.trim());

  /// Exact alarms are asked for once, ever; after that the slip says
  /// "He may be a few minutes late".
  Future<bool> askedExactAlarms() async =>
      await _store.read(_askedExact) == 'yes';
  Future<void> setAskedExactAlarms() => _store.write(_askedExact, 'yes');
}

/// "sk_1…9f2c". Shows enough to recognise, never enough to use.
String maskSecret(String? value) {
  if (value == null || value.isEmpty) return 'Not set';
  if (value.length <= 8) return '••••';
  return '${value.substring(0, 4)}••••${value.substring(value.length - 4)}';
}
