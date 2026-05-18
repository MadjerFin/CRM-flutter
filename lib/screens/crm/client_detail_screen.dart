import 'package:flutter/material.dart';
import '../../services/client_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/status_badge.dart';

class ClientDetailScreen extends StatefulWidget {
  final String clientId;
  const ClientDetailScreen({super.key, required this.clientId});
  @override State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  final _noteCtrl = TextEditingController();

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final p = await ClientService.getProfile360(widget.clientId);
      setState(() { _profile = p; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _addNote() async {
    if (_noteCtrl.text.trim().isEmpty) return;
    try {
      await ClientService.addAnnotation(widget.clientId, _noteCtrl.text.trim());
      _noteCtrl.clear();
      _load();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anotação salva!'), backgroundColor: Colors.green));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_profile == null) return const Scaffold(body: Center(child: Text('Erro ao carregar')));

    final client = _profile!['client'] as Map<String, dynamic>;
    final messages = (_profile!['lastMessages'] as List?) ?? [];
    final annotations = (_profile!['annotations'] as List?) ?? [];
    final tasks = (_profile!['openTasks'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(client['name'] ?? 'Cliente')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card principal
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(children: [
                      CircleAvatar(radius: 30, backgroundColor: AppTheme.primary,
                        child: Text(client['name'][0], style: const TextStyle(color: Colors.white, fontSize: 24))),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(client['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(client['email'], style: TextStyle(color: Colors.grey.shade600)),
                        if (client['company'] != null) Text(client['company'], style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 4),
                        StatusBadge(client['status'] ?? 'ACTIVE'),
                      ])),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      _InfoChip(Icons.bar_chart, 'Score', '${client['score'] ?? 0}'),
                      const SizedBox(width: 8),
                      _InfoChip(Icons.label, 'Segmento', client['segmentName'] ?? '—'),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      _InfoChip(Icons.business, 'Setor', client['sector'] ?? '—'),
                      const SizedBox(width: 8),
                      _InfoChip(Icons.corporate_fare, 'Porte', client['companyLevel'] ?? '—'),
                    ]),
                    if (client['employeeCount'] != null || client['city'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(children: [
                          if (client['employeeCount'] != null)
                            _InfoChip(Icons.people_outline, 'Funcionários', '${client['employeeCount']}'),
                          if (client['employeeCount'] != null) const SizedBox(width: 8),
                          if (client['city'] != null)
                            _InfoChip(Icons.location_on_outlined, 'Cidade',
                              '${client['city']}${client['state'] != null ? '/${client['state']}' : ''}'),
                        ]),
                      ),
                    if (client['tags'] != null && client['tags'].isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(spacing: 6, children: (client['tags'] as String).split(',').map((t) =>
                          Chip(label: Text(t.trim(), style: const TextStyle(fontSize: 11)),
                            backgroundColor: AppTheme.primary.withAlpha(25))).toList()),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Anotações rápidas
            _SectionTitle('Anotações', Icons.note_alt_outlined),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ...annotations.map((a) => ListTile(dense: true,
                      leading: const Icon(Icons.sticky_note_2_outlined, size: 18, color: AppTheme.primary),
                      title: Text(a.toString(), style: const TextStyle(fontSize: 13)))),
                    const Divider(),
                    Row(children: [
                      Expanded(child: TextField(controller: _noteCtrl,
                        decoration: const InputDecoration(hintText: 'Nova anotação...',
                          isDense: true, border: OutlineInputBorder()))),
                      const SizedBox(width: 8),
                      IconButton.filled(icon: const Icon(Icons.save), onPressed: _addNote,
                        style: IconButton.styleFrom(backgroundColor: AppTheme.primary)),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Últimas mensagens
            _SectionTitle('Últimas mensagens', Icons.chat_outlined),
            ...messages.take(5).map((m) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(dense: true,
                leading: const Icon(Icons.message_outlined, color: AppTheme.primary, size: 18),
                title: Text(m['content'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(m['status'].toString(), style: const TextStyle(fontSize: 11))),
            )),

            // Tarefas abertas
            if (tasks.isNotEmpty) ...[
              const SizedBox(height: 8),
              _SectionTitle('Tarefas abertas', Icons.task_alt),
              ...tasks.map((t) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(dense: true,
                  leading: const Icon(Icons.check_box_outline_blank, color: AppTheme.accent),
                  title: Text(t.toString())),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoChip(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Icon(icon, size: 16, color: AppTheme.primary),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ]),
      ]),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle(this.title, this.icon);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 8),
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    ]),
  );
}
