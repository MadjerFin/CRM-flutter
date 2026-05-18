import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/message_model.dart';
import '../../services/auth_service.dart';
import '../../services/message_service.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  const ChatScreen({super.key, required this.userId});
  @override State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<MessageModel> _messages = [];
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  String _quickCmd = '';
  Timer? _pollTimer;

  // Comandos rápidos
  static const _commands = {
    '/promo': '🎉 Temos uma promoção especial para você!',
    '/boleto': '📄 Segue o boleto para pagamento.',
    '/agradecer': '🙏 Obrigado pela sua preferência!',
    '/evento': '📅 Convidamos você para nosso próximo evento.',
    '/info': '📌 Seguem as informações solicitadas.',
  };

  @override
  void initState() {
    super.initState();
    _load();
    _ctrl.addListener(_onTyping);
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) => _loadSilent());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadSilent() async {
    try {
      final msgs = await MessageService.getConversation(widget.userId);
      if (!mounted) return;
      if (msgs.length != _messages.length) {
        setState(() => _messages = msgs);
        _scrollBottom();
      }
    } catch (_) {}
  }

  void _onTyping() {
    final text = _ctrl.text;
    if (text.startsWith('/')) setState(() => _quickCmd = text);
    else setState(() => _quickCmd = '');
  }

  Future<void> _load() async {
    try {
      final msgs = await MessageService.getConversation(widget.userId);
      setState(() => _messages = msgs);
      _scrollBottom();
    } catch (_) {}
  }

  Future<void> _send([String? override]) async {
    final text = override ?? _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      final msg = await MessageService.sendMessage(
        receiverId: widget.userId, content: text);
      _ctrl.clear();
      setState(() { _messages.add(msg); _quickCmd = ''; });
      _scrollBottom();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao enviar mensagem'), backgroundColor: Colors.red));
    } finally {
      setState(() => _sending = false);
    }
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final myId = AuthService.currentUser?.userId;
    return Scaffold(
      appBar: AppBar(title: const Text('Conversa')),
      body: Column(
        children: [
          // Sugestões de comandos rápidos
          if (_quickCmd.startsWith('/') && _quickCmd.length > 1)
            Container(
              color: Colors.white,
              child: Column(
                children: _commands.entries
                  .where((e) => e.key.startsWith(_quickCmd))
                  .map((e) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.flash_on, color: AppTheme.primary, size: 18),
                    title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
                    subtitle: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () { _ctrl.text = e.value; _send(e.value); },
                  )).toList(),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isMe = m.senderId == myId;
                return _MessageBubble(message: m, isMe: isMe);
              },
            ),
          ),
          // Barra de entrada
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    maxLines: 3, minLines: 1,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      hintText: 'Mensagem... (/ para comandos rápidos)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _sending
                  ? const CircularProgressIndicator()
                  : IconButton.filled(
                      icon: const Icon(Icons.send),
                      onPressed: _send,
                      style: IconButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Text(message.senderName, style: const TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 12, color: AppTheme.primary)),
            Text(message.content, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
            const SizedBox(height: 4),
            Text(DateFormat('HH:mm').format(message.sentAt),
              style: TextStyle(fontSize: 10, color: isMe ? Colors.white60 : Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}
