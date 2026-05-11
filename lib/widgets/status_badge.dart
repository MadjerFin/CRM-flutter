import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final map = {
      'ACTIVE':    (Colors.green.shade100,  Colors.green.shade800,  'Ativo'),
      'INACTIVE':  (Colors.grey.shade100,   Colors.grey.shade800,   'Inativo'),
      'BLOCKED':   (Colors.red.shade100,    Colors.red.shade800,    'Bloqueado'),
      'PROSPECT':  (Colors.blue.shade100,   Colors.blue.shade800,   'Prospect'),
      'SENT':      (Colors.blue.shade100,   Colors.blue.shade800,   'Enviada'),
      'DRAFT':     (Colors.orange.shade100, Colors.orange.shade800, 'Rascunho'),
      'FAILED':    (Colors.red.shade100,    Colors.red.shade800,    'Falha'),
    };
    final (bg, fg, label) = map[status] ?? (Colors.grey.shade100, Colors.grey.shade800, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
