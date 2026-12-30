import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/vault_item.dart';

/// Fetches `vault_items` directly from Supabase.
class VaultService {
  const VaultService();

  /// Queries all columns of `vault_items` ordered by `created_at` descending.
  Future<List<VaultItem>> fetchVaultItems({SupabaseClient? client}) async {
    final SupabaseClient supabase = client ?? Supabase.instance.client;

    final List<dynamic> rows = await supabase
        .from('vault_items')
        .select()
        .order('created_at', ascending: false);

    return rows
        .map((dynamic row) => VaultItem.fromMap(row as Map<String, dynamic>))
        .toList();
  }
}
