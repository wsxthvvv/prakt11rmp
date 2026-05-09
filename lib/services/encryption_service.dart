import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

class EncryptionService {
  EncryptionService._();

  static const String _secret = 'prakt11_super_secret_key_for_aes_2026';
  static const String _ivCipherSeparator = ':';

  static final Key _key = Key(_createAesKey());
  static final IV _legacyIv = IV.fromLength(16);
  static final Encrypter _encrypter = Encrypter(AES(_key));

  static Uint8List _createAesKey() {
    final digest = sha256.convert(utf8.encode(_secret));
    return Uint8List.fromList(digest.bytes);
  }

  static String encryptText(String plainText) {
    final iv = IV.fromSecureRandom(16);
    final encrypted = _encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}$_ivCipherSeparator${encrypted.base64}';
  }

  static String decryptText(String stored) {
    final sep = stored.indexOf(_ivCipherSeparator);
    if (sep > 0 && sep < stored.length - 1) {
      final iv = IV.fromBase64(stored.substring(0, sep));
      final cipher = Encrypted.fromBase64(stored.substring(sep + 1));
      return _encrypter.decrypt(cipher, iv: iv);
    }
    return _encrypter.decrypt64(stored, iv: _legacyIv);
  }
}
