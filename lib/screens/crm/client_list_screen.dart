import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/client_model.dart';
import '../../services/client_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/status_badge.dart';

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({super.key});
  @override State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  List<ClientModel> _clients = [];
  bool _loading = true;
  final _search = TextEditingController();
  String? _statusFilter;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final c = await ClientService.getClients(status: _statusFilter);
      setState(() { _clients = c; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  List<ClientModel> get _filtered {
    if (_search.text.isEmpty) return _clients;
    return _clients.where((c) =>
      c.name.toLowerCase().contains(_search.text.toLowerCase()) ||
      (c.tags ?? '').toLowerCase().contains(_search.text.toLowerCase()) ||
      (c.company ?? '').toLowerCase().contains(_search.text.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CRM — Clientes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/crm/new');
          _load();
        },
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _search, onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'Buscar por nome, tag ou empresa...', prefixIcon: Icon(Icons.search)),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [null, 'ACTIVE', 'INACTIVE', 'PROSPECT', 'BLOCKED'].map((s) =>
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s ?? 'Todos'),
                    selected: _statusFilter == s,
                    onSelected: (_) { setState(() => _statusFilter = s); _load(); },
                    selectedColor: AppTheme.primary.withOpacity(0.15),
                  ),
                )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final c = _filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primary,
                            radius: 24,
                            child: Text(c.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                          ),
                          title: Row(children: [
                            Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            StatusBadge(c.status),
                          ]),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(c.company ?? c.email, style: TextStyle(color: Colors.grey.shade600)),
                              const SizedBox(height: 2),
                              Row(children: [
                                if (c.sector != null) ...[
                                  const Icon(Icons.category_outlined, size: 12, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(c.sector!, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  const SizedBox(width: 8),
                                ],
                                if (c.companyLevel != null) ...[
                                  const Icon(Icons.bar_chart, size: 12, color: Colors.grey),
                                  const SizedBox(width: 3),
                                  Text(c.companyLevel!, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                                if (c.score != null) ...[
                                  const Spacer(),
                                  const Icon(Icons.star, color: AppTheme.accent, size: 13),
                                  Text(' ${c.score!.toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ]),
                              if (c.tags != null && c.tags!.isNotEmpty)
                                Wrap(
                                  spacing: 4,
                                  children: c.tags!.split(',').map((t) =>
                                    Chip(label: Text(t.trim(), style: const TextStyle(fontSize: 10)),
                                      padding: EdgeInsets.zero, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)
                                  ).toList(),
                                ),
                            ],
                          ),
                          onTap: () => context.push('/crm/${c.id}'),
                        ),
                      );
                    },
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
