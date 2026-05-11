class SegmentModel {
  final int id;
  final String name;
  final String? description;

  SegmentModel({required this.id, required this.name, this.description});

  factory SegmentModel.fromJson(Map<String, dynamic> j) =>
    SegmentModel(id: (j['id'] as num).toInt(), name: j['name'], description: j['description']);
}
