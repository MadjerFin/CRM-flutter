class CampaignModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final String segmentName;
  final String status;
  final String? deeplink;
  final DateTime? sentAt;
  final DateTime createdAt;

  CampaignModel({required this.id, required this.title, required this.body,
    required this.type, required this.segmentName, required this.status,
    this.deeplink, this.sentAt, required this.createdAt});

  factory CampaignModel.fromJson(Map<String, dynamic> j) => CampaignModel(
    id: j['id'].toString(),
    title: j['title'] ?? '',
    body: j['body'] ?? '',
    type: j['type'] ?? 'PROMO',
    segmentName: j['segmentName'] ?? '',
    status: j['status'] ?? 'DRAFT',
    deeplink: j['deeplink'],
    sentAt: j['sentAt'] != null ? DateTime.parse(j['sentAt']) : null,
    createdAt: DateTime.parse(j['createdAt']),
  );
}
