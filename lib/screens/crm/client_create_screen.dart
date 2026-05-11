import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/api_service.dart';
import '../../utils/app_theme.dart';
import '../../widgets/wtc_button.dart';

class ClientCreateScreen extends StatefulWidget {
  const ClientCreateScreen({super.key});
  @override State<ClientCreateScreen> createState() => _ClientCreateScreenState();
}

class _ClientCreateScreenState extends State<ClientCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  // Usuário
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();

  // Empresa
  final _companyCtrl = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _stateCtrl   = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _tagsCtrl    = TextEditingController();
  final _empCtrl     = TextEditingController();

  int? _segmentId;
  String _sector = 'OUTROS';
  String _level  = 'PEQUENA';
  double _score  = 50;
  List<Map<String, dynamic>> _segments = [];

  static const _sectors = ['FINANCEIRO','INDUSTRIAL','COMERCIO','TECNOLOGIA',
    'SAUDE','EDUCACAO','SERVICOS','AGRONEGOCIO','OUTROS'];
  static const _levels  = ['STARTUP','PEQUENA','MEDIA','GRANDE','ENTERPRISE'];

  @override
  void initState() { super.initState(); _loadSegments(); }

  Future<void> _loadSegments() async {
    try {
      final res = await ApiService.get('/segments');
      setState(() => _segments = List<Map<String, dynamic>>.from(res['data']));
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      // 1. Registrar usuário com role CLIENT
      final regRes = await ApiService.post('/auth/register', {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'password': _passCtrl.text,
        'role': 'CLIENT',
      }, auth: false);
      final userId = (regRes['data']['userId'] as num).toInt();

      await ApiService.post('/crm/clients', {
        'userId': userId,
        if (_segmentId != null) 'segmentId': _segmentId,
        'company': _companyCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'state': _stateCtrl.text.trim().toUpperCase(),
        'website': _websiteCtrl.text.trim(),
        'tags': _tagsCtrl.text.trim(),
        'sector': _sector,
        'companyLevel': _level,
        'score': _score,
        'employeeCount': int.tryParse(_empCtrl.text.trim()) ?? 0,
        'status': 'ACTIVE',
      });

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Cliente cadastrado com sucesso!'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Cliente')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Section('Dados de Acesso', Icons.lock_outline),
              _field(_nameCtrl, 'Nome completo', Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null),
              _field(_emailCtrl, 'E-mail', Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null),
              _field(_passCtrl, 'Senha (mín. 6 caracteres)', Icons.lock_outline,
                obscure: true,
                validator: (v) => (v?.length ?? 0) < 6 ? 'Mínimo 6 caracteres' : null),
              const SizedBox(height: 20),

              _Section('Dados Empresariais', Icons.business),
              _field(_companyCtrl, 'Empresa', Icons.corporate_fare),
              _field(_phoneCtrl, 'Telefone', Icons.phone_outlined, keyboard: TextInputType.phone),
              _field(_websiteCtrl, 'Website', Icons.language_outlined, keyboard: TextInputType.url),
              _field(_tagsCtrl, 'Tags (separadas por vírgula)', Icons.label_outline),
              _field(_empCtrl, 'Nº de funcionários', Icons.people_outline, keyboard: TextInputType.number),

              Row(children: [
                Expanded(child: _field(_cityCtrl, 'Cidade', Icons.location_city_outlined)),
                const SizedBox(width: 12),
                SizedBox(width: 80, child: _field(_stateCtrl, 'UF', Icons.map_outlined,
                  validator: (v) => (v?.length ?? 0) > 2 ? 'Máx 2' : null)),
              ]),
              const SizedBox(height: 20),

              _Section('Classificação', Icons.tune),
              DropdownButtonFormField<String>(
                value: _sector,
                decoration: const InputDecoration(labelText: 'Setor de atuação', prefixIcon: Icon(Icons.category_outlined)),
                items: _sectors.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _sector = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _level,
                decoration: const InputDecoration(labelText: 'Porte da empresa', prefixIcon: Icon(Icons.bar_chart)),
                items: _levels.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                onChanged: (v) => setState(() => _level = v!),
              ),
              const SizedBox(height: 12),
              if (_segments.isNotEmpty)
                DropdownButtonFormField<int>(
                  value: _segmentId,
                  decoration: const InputDecoration(labelText: 'Segmento', prefixIcon: Icon(Icons.group_outlined)),
                  items: _segments.map((s) => DropdownMenuItem(
                    value: (s['id'] as num).toInt(), child: Text(s['name']))).toList(),
                  onChanged: (v) => setState(() => _segmentId = v),
                ),
              const SizedBox(height: 12),
              Text('Score inicial: ${_score.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: _score, min: 0, max: 100, divisions: 20,
                activeColor: AppTheme.primary,
                label: _score.toStringAsFixed(0),
                onChanged: (v) => setState(() => _score = v),
              ),
              const SizedBox(height: 32),
              WtcButton(label: 'Cadastrar Cliente', icon: Icons.person_add, loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {
    TextInputType? keyboard, bool obscure = false, String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: ctrl, obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    ),
  );
}

class _Section extends StatelessWidget {
  final String title; final IconData icon;
  const _Section(this.title, this.icon);
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 8),
      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.primary)),
    ]),
  );
}
