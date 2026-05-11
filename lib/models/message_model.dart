class MessageModel {
  final int id;
  final int senderId;
  final String senderName;
  final int? receiverId;
  final int? segmentId;
  final String content;
  final String type;
  final String status;
  final String? deeplink;
  final DateTime sentAt;

  MessageModel({required this.id, required this.senderId, required this.senderName,
    this.receiverId, this.segmentId, required this.content, required this.type,
    required this.status, this.deeplink, required this.sentAt});

  factory MessageModel.fromJson(Map<String, dynamic> j) => MessageModel(
    id: (j['id'] as num).toInt(),
    senderId: (j['senderId'] as num).toInt(),
    senderName: j['senderName'],
    receiverId: j['receiverId'] != null ? (j['receiverId'] as num).toInt() : null,
    segmentId: j['segmentId'] != null ? (j['segmentId'] as num).toInt() : null,
    content: j['content'], type: j['type'], status: j['status'],
    deeplink: j['deeplink'], sentAt: DateTime.parse(j['sentAt']));
}
