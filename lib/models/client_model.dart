class ClientModel {
  final int id;
  final int userId;
  final String name;
  final String email;
  final int? segmentId;
  final String? segmentName;
  final String? tags;
  final double? score;
  final String status;
  final String? phone;
  final String? company;
  final int? employeeCount;
  final String? sector;
  final String? companyLevel;
  final String? website;
  final String? city;
  final String? state;

  ClientModel({
    required this.id, required this.userId, required this.name,
    required this.email, this.segmentId, this.segmentName, this.tags,
    this.score, required this.status, this.phone, this.company,
    this.employeeCount, this.sector, this.companyLevel,
    this.website, this.city, this.state,
  });

  factory ClientModel.fromJson(Map<String, dynamic> j) => ClientModel(
    id: (j['id'] as num).toInt(),
    userId: (j['userId'] as num).toInt(),
    name: j['name'], email: j['email'],
    segmentId: j['segmentId'] != null ? (j['segmentId'] as num).toInt() : null,
    segmentName: j['segmentName'], tags: j['tags'],
    score: j['score'] != null ? (j['score'] as num).toDouble() : null,
    status: j['status'], phone: j['phone'], company: j['company'],
    employeeCount: j['employeeCount'] != null ? (j['employeeCount'] as num).toInt() : null,
    sector: j['sector'], companyLevel: j['companyLevel'],
    website: j['website'], city: j['city'], state: j['state'],
  );
}
