import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vault_item.dart';
import '../services/vault_service.dart';

/// Page displaying a credentials table with equally spaced columns.
class EmptyPage extends StatefulWidget {
  /// Creates [EmptyPage].
  const EmptyPage({
    super.key,
    this.fetchItems,
    this.onSignOut,
  });

  /// Optional loader override for fetching [VaultItem] rows (useful in tests).
  final Future<List<VaultItem>> Function()? fetchItems;

  /// Optional sign-out override (useful in tests).
  final Future<void> Function()? onSignOut;

  @override
  State<EmptyPage> createState() => _EmptyPageState();
}

class _EmptyPageState extends State<EmptyPage> {
  static const List<String> _columns = <String>[
    'Title',
    'Username',
    'Password',
  ];

  final VaultService _vaultService = const VaultService();
  late Future<List<VaultItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadItems();
  }

  Future<List<VaultItem>> _loadItems() {
    if (widget.fetchItems != null) {
      return widget.fetchItems!();
    }
    return _vaultService.fetchVaultItems();
  }

  Future<void> _refresh() async {
    setState(() {
      _itemsFuture = _loadItems();
    });
    await _itemsFuture;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle? headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: widget.onSignOut ?? () => FirebaseAuth.instance.signOut(),
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<VaultItem>>(
          future: _itemsFuture,
          builder: (BuildContext context, AsyncSnapshot<List<VaultItem>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _refresh,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final List<VaultItem> items = snapshot.data ?? <VaultItem>[];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Table(
                  defaultColumnWidth: const FlexColumnWidth(1),
                  border: TableBorder(
                    bottom: BorderSide(color: Theme.of(context).dividerColor),
                    horizontalInside: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  children: [
                    TableRow(
                      children: _columns
                          .map(
                            (String label) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ),
                              child: Text(label, style: headerStyle),
                            ),
                          )
                          .toList(),
                    ),
                    ...items.map(
                      (VaultItem item) => TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            child: Text(item.title ?? item.encryptedPayload),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            child: Text(item.username ?? ''),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            child: Text(item.password ?? ''),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
