import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/app_theme.dart';

class SegmentListScreen extends StatefulWidget {
  const SegmentListScreen({super.key});
  @override State<SegmentListScreen> createState() => _SegmentListScreenState();
}

class _SegmentListScreenState extends State<SegmentListScreen> {
  List<Map<String, dynamic>> _segments = [];
  bool _loading = true;
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/segments');
      setState(() { _segments = List<Map<String, dynamic>>.from(res['data']); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _create() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    try {
      await ApiService.post('/segments', {
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
      });
      _nameCtrl.clear(); _descCtrl.clear();
      if (!mounted) return;
      Navigator.pop(context);
      _load();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Segmento criado!'), backgroundColor: Colors.green));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _delete(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Excluir segmento'),
        content: Text('Excluir "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogCtx).pop(false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.delete('/segments/$id');
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    }
  }

  void _showCreate() {
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Novo Segmento', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Nome do segmento', prefixIcon: Icon(Icons.label_outline))),
          const SizedBox(height: 12),
          TextField(controller: _descCtrl, maxLines: 2,
            decoration: const InputDecoration(labelText: 'Descrição (opcional)', prefixIcon: Icon(Icons.notes))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity,
            child: FilledButton.icon(
              onPressed: _create,
              icon: const Icon(Icons.add),
              label: const Text('Criar Segmento'),
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
            )),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Segmentos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreate,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo Segmento'),
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: _segments.isEmpty
              ? const Center(child: Text('Nenhum segmento cadastrado.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _segments.length,
                  itemBuilder: (_, i) {
                    final s = _segments[i];
                    final id = (s['id'] as num).toInt();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primary,
                          child: Text(s['name'].toString()[0],
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(s['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: s['description'] != null && s['description'].toString().isNotEmpty
                          ? Text(s['description'].toString()) : null,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _delete(id, s['name'].toString()),
                        ),
                      ),
                    );
                  },
                ),
          ),
    );
  }
}
