class MessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String? receiverId;
  final String? segmentId;
  final String content;
  final String type;
  final String status;
  final String? deeplink;
  final DateTime sentAt;

  MessageModel({required this.id, required this.senderId, required this.senderName,
    this.receiverId, this.segmentId, required this.content, required this.type,
    required this.status, this.deeplink, required this.sentAt});

  factory MessageModel.fromJson(Map<String, dynamic> j) => MessageModel(
    id: j['id'].toString(),
    senderId: j['senderId'].toString(),
    senderName: j['senderName'] ?? '',
    receiverId: j['receiverId']?.toString(),
    segmentId: j['segmentId']?.toString(),
    content: j['content'] ?? '',
    type: j['type'] ?? 'TEXT',
    status: j['status'] ?? 'SENT',
    deeplink: j['deeplink'],
    sentAt: DateTime.parse(j['sentAt']),
  );
}
