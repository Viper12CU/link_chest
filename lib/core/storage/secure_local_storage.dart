import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Persiste la sesión de Supabase en el almacenamiento seguro del dispositivo.
///
/// `supabase_flutter` usa `SharedPreferences` por defecto, que guarda la
/// sesión (incluido el refresh token) en texto plano. Este adaptador usa
/// `flutter_secure_storage`: Keychain en iOS/macOS, cifrado con AES-GCM en
/// Android.
class SecureLocalStorage extends AuthAsyncStorage {
  const SecureLocalStorage();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<String?> getItem(String key) => _storage.read(key: key);

  @override
  Future<void> setItem(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> removeItem(String key) => _storage.delete(key: key);
}
