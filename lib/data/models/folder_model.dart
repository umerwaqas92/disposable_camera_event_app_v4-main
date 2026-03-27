class FolderModel {
  final String id;
  final String eventId;
  final String name;
  final DateTime createdAt;

  FolderModel({
    required this.id,
    required this.eventId,
    required this.name,
    required this.createdAt,
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) {
    return FolderModel(
      id: json['id'],
      eventId: json['event_id'],
      name: json['name'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'event_id': eventId,
      'name': name,
      'created_at': createdAt.toIso8601String(),
    };

    if (id.isNotEmpty) {
      data['id'] = id;
    }

    return data;
  }
}
