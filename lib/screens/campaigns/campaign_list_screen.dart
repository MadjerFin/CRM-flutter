import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/campaign_model.dart';
import '../../services/campaign_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'package:intl/intl.dart';

class CampaignListScreen extends StatefulWidget {
  const CampaignListScreen({super.key});
  @override State<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends State<CampaignListScreen> {
  List<CampaignModel> _campaigns = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final c = await CampaignService.getCampaigns();
      setState(() { _campaigns = c; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _send(CampaignModel c) async {
    final confirm = await showDialog<bool>(context: context, builder: (dialogCtx) =>
      AlertDialog(
        title: const Text('Enviar campanha'),
        content: Text('Enviar "${c.title}" para o segmento "${c.segmentName}" agora?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogCtx).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(dialogCtx).pop(true), child: const Text('Enviar')),
        ],
      ));
    if (confirm != true) return;
    try {
      await CampaignService.sendCampaign(c.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campanha enviada com sucesso! 🚀'), backgroundColor: Colors.green));
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campanhas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/campaigns/new'),
        icon: const Icon(Icons.add), label: const Text('Nova campanha'),
        backgroundColor: AppTheme.primary, foregroundColor: Colors.white,
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: _campaigns.isEmpty
              ? const Center(child: Text('Nenhuma campanha criada ainda.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: _campaigns.length,
                  itemBuilder: (_, i) {
                    final c = _campaigns[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text(c.type, style: const TextStyle(fontSize: 11,
                                    color: AppTheme.primary, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(c.status),
                              const Spacer(),
                              Text(DateFormat('dd/MM/yy').format(c.createdAt),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                            ]),
                            const SizedBox(height: 10),
                            Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(c.body, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                            const SizedBox(height: 10),
                            Row(children: [
                              const Icon(Icons.group_outlined, size: 14, color: AppTheme.primary),
                              const SizedBox(width: 4),
                              Text(c.segmentName, style: const TextStyle(fontSize: 12, color: AppTheme.primary)),
                              const Spacer(),
                              if (c.status == 'DRAFT')
                                ElevatedButton.icon(
                                  onPressed: () => _send(c),
                                  icon: const Icon(Icons.send, size: 14),
                                  label: const Text('Enviar agora'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    textStyle: const TextStyle(fontSize: 12)),
                                ),
                              if (c.sentAt != null)
                                Text('Enviada ${DateFormat('dd/MM HH:mm').format(c.sentAt!)}',
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                            ]),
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
