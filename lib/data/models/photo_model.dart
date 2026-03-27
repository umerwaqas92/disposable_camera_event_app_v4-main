class PhotoModel {
  final String id;
  final String eventId;
  final String? folderId;
  final String userId;
  final String photoUrl;
  final DateTime capturedAt;
  final Map<String, dynamic>? metadata;

  PhotoModel({
    required this.id,
    required this.eventId,
    this.folderId,
    required this.userId,
    required this.photoUrl,
    required this.capturedAt,
    this.metadata,
  });

  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['id'],
      eventId: json['event_id'],
      folderId: json['folder_id'],
      userId: json['user_id'],
      photoUrl: json['photo_url'],
      capturedAt: DateTime.parse(json['captured_at']),
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'event_id': eventId,
      'folder_id': folderId,
      'user_id': userId,
      'photo_url': photoUrl,
      'captured_at': capturedAt.toIso8601String(),
      'metadata': metadata,
    };

    if (id.isNotEmpty) {
      data['id'] = id;
    }

    return data;
  }
}
