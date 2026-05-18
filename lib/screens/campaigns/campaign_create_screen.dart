import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/segment_model.dart';
import '../../services/campaign_service.dart';
import '../../services/api_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/wtc_button.dart';

class CampaignCreateScreen extends StatefulWidget {
  const CampaignCreateScreen({super.key});
  @override State<CampaignCreateScreen> createState() => _CampaignCreateScreenState();
}

class _CampaignCreateScreenState extends State<CampaignCreateScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _titleCtrl   = TextEditingController();
  final _bodyCtrl    = TextEditingController();
  final _deeplinkCtrl = TextEditingController();
  String _type = 'PROMO';
  String? _segmentId;
  List<SegmentModel> _segments = [];
  bool _loading = false;
  bool _sending = false;

  static const _types = ['PROMO', 'INVITE', 'BANNER', 'COMUNICADO'];

  @override
  void initState() { super.initState(); _loadSegments(); }

  Future<void> _loadSegments() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/segments');
      final list = (res['data'] as List).map((e) => SegmentModel.fromJson(e)).toList();
      setState(() { _segments = list; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _submit(bool sendNow) async {
    if (!_formKey.currentState!.validate()) return;
    if (_segmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um segmento'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _sending = true);
    try {
      final campaign = await CampaignService.createCampaign(
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
        type: _type,
        segmentId: _segmentId!,
        deeplink: _deeplinkCtrl.text.trim().isNotEmpty ? _deeplinkCtrl.text.trim() : null,
      );
      if (sendNow) await CampaignService.sendCampaign(campaign.id);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final label = sendNow ? 'Campanha enviada! 🚀' : 'Campanha salva como rascunho';
      context.go('/campaigns');
      Future.microtask(() => messenger.showSnackBar(
        SnackBar(content: Text(label), backgroundColor: Colors.green)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Campanha')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Título da campanha', prefixIcon: Icon(Icons.title)),
                validator: (v) => v!.isEmpty ? 'Informe o título' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bodyCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Mensagem', prefixIcon: Icon(Icons.message)),
                validator: (v) => v!.isEmpty ? 'Informe a mensagem' : null,
              ),
              const SizedBox(height: 16),

              const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _types.map((t) => ChoiceChip(
                  label: Text(t),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: AppTheme.primary.withAlpha(38),
                )).toList(),
              ),
              const SizedBox(height: 16),

              _loading
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<String>(
                    value: _segmentId,
                    decoration: const InputDecoration(
                      labelText: 'Segmento de destino',
                      prefixIcon: Icon(Icons.group),
                    ),
                    items: _segments.map((s) =>
                      DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setState(() => _segmentId = v),
                  ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deeplinkCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deeplink (opcional)',
                  hintText: 'wtc://perfil, wtc://eventos...',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
              const SizedBox(height: 32),

              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _sending ? null : () => _submit(false),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Salvar rascunho'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WtcButton(
                    label: 'Enviar agora',
                    icon: Icons.send,
                    loading: _sending,
                    onPressed: () => _submit(true),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
