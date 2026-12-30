import 'dart:convert';

/// Represents a vault row fetched from Supabase `vault_items`.
class VaultItem {
  /// Creates a [VaultItem].
  const VaultItem({
    this.id = '',
    this.encryptedPayload = '',
    this.nonce = '',
    this.kdfSalt = '',
    this.createdAt,
    this.updatedAt,
    this.title,
    this.username,
    this.password,
  });

  /// Creates a [VaultItem] from a Supabase `vault_items` row map.
  factory VaultItem.fromMap(Map<String, dynamic> map) {
    String? title = map['title']?.toString();
    String? username = map['username']?.toString();
    String? password = map['password']?.toString();
    final String encryptedPayload = (map['encrypted_payload'] ?? '').toString();

    if (title == null &&
        username == null &&
        password == null &&
        encryptedPayload.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(encryptedPayload);
        if (decoded is Map<String, dynamic>) {
          title = decoded['title']?.toString();
          username = decoded['username']?.toString();
          password = decoded['password']?.toString();
        }
      } catch (_) {
        // Not JSON; keep raw encryptedPayload.
      }
    }

    return VaultItem(
      id: (map['id'] ?? '').toString(),
      encryptedPayload: encryptedPayload,
      nonce: (map['nonce'] ?? '').toString(),
      kdfSalt: (map['kdf_salt'] ?? '').toString(),
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()),
      updatedAt: DateTime.tryParse((map['updated_at'] ?? '').toString()),
      title: title,
      username: username,
      password: password,
    );
  }

  /// Optional primary key from `vault_items`.
  final String id;

  /// Raw payload column if present.
  final String encryptedPayload;

  /// Nonce/IV if present.
  final String nonce;

  /// Salt if present.
  final String kdfSalt;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Entry title.
  final String? title;

  /// Entry username.
  final String? username;

  /// Entry password.
  final String? password;
}
