class SegmentModel {
  final String id;
  final String name;
  final String? description;

  SegmentModel({required this.id, required this.name, this.description});

  factory SegmentModel.fromJson(Map<String, dynamic> j) =>
    SegmentModel(id: j['id'].toString(), name: j['name'] ?? '', description: j['description']);
}
