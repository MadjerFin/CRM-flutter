import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/client_model.dart';
import '../../services/auth_service.dart';
import '../../services/client_service.dart';
import '../../utils/app_theme.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<ClientModel> _clients = [];
  bool _loading = true;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final c = await ClientService.getClients();
      setState(() { _clients = c; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  List<ClientModel> get _filtered {
    if (_search.text.isEmpty) return _clients;
    return _clients.where((c) =>
      c.name.toLowerCase().contains(_search.text.toLowerCase()) ||
      c.email.toLowerCase().contains(_search.text.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () async {
            await AuthService.logout();
            if (mounted) context.go('/login');
          }),
        ],
      ),
      body: Column(
        children: [
          if (user?.isOperator == true)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Buscar cliente...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (_, i) {
                    final c = _filtered[i];
                    return Dismissible(
                      key: Key(c.id.toString()),
                      direction: DismissDirection.startToEnd,
                      background: Container(
                        color: AppTheme.accent,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        child: const Row(children: [
                          Icon(Icons.star, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Importante', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                      confirmDismiss: (_) async { return false; }, // só marca, não remove
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primary,
                          child: Text(c.name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(c.email, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        trailing: c.segmentName != null
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10)),
                              child: Text(c.segmentName!, style: const TextStyle(fontSize: 11, color: AppTheme.primary)))
                          : null,
                        onTap: () => context.push('/chat/${c.userId}'),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
