import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/items_api.dart';
import 'edit_page.dart';

class DetailPage extends StatefulWidget {
  final ItemsApi api;
  final int itemId;
  const DetailPage({super.key, required this.api, required this.itemId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Item> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.getById(widget.itemId);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete item?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await widget.api.delete(widget.itemId);
    if (mounted) Navigator.pop(context, true); // tell Home to refresh
  }

  Future<void> _refresh() async {
    final f = widget.api.getById(widget.itemId); // start async work
    setState(() {                                 // ONLY assign state here
      _future = f;
    });
    await f;                                      // optional wait outside
  }

  Future<void> _edit(Item item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditPage(api: widget.api, existing: item)),
    );
    if (changed == true) {
      await _refresh(); // re-fetch detail safely
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated')));
    }
  }

  // Simple price formatter without extra packages
  String _fmtPrice(double v) => '\$${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: FutureBuilder<Item>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final item = snap.data!;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name (headline)
                Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),

                // ID + Category line
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('ID: ${item.id ?? '—'}'),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(item.category.isEmpty ? 'No category' : item.category),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Price
                Text('Price', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(_fmtPrice(item.price), style: Theme.of(context).textTheme.titleLarge),

                const SizedBox(height: 16),

                // Description
                Text('Description', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(item.description?.trim().isEmpty == true ? '—' : (item.description ?? '—')),

                const Spacer(),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _edit(item),
                        child: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: _delete,
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
