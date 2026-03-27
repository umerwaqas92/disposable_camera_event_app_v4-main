class LocalPhotoModel {
  final String id;
  final String eventId;
  final String? folderId;
  final String localPath;
  final DateTime capturedAt;
  final bool isUploaded;
  final String filmStockName; // Added for filter support

  LocalPhotoModel({
    required this.id,
    required this.eventId,
    this.folderId,
    required this.localPath,
    required this.capturedAt,
    this.isUploaded = false,
    this.filmStockName = 'Vintage 90s', // Default
  });

  factory LocalPhotoModel.fromJson(Map<String, dynamic> json) {
    return LocalPhotoModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      folderId: json['folderId'] as String?,
      localPath: json['localPath'] as String,
      capturedAt: DateTime.parse(json['capturedAt'] as String),
      isUploaded: json['isUploaded'] as bool? ?? false,
      filmStockName: json['filmStockName'] as String? ?? 'Vintage 90s',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'folderId': folderId,
      'localPath': localPath,
      'capturedAt': capturedAt.toIso8601String(),
      'isUploaded': isUploaded,
      'filmStockName': filmStockName,
    };
  }

  LocalPhotoModel copyWith({
    String? id,
    String? eventId,
    String? folderId,
    String? localPath,
    DateTime? capturedAt,
    bool? isUploaded,
    String? filmStockName,
  }) {
    return LocalPhotoModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      folderId: folderId ?? this.folderId,
      localPath: localPath ?? this.localPath,
      capturedAt: capturedAt ?? this.capturedAt,
      isUploaded: isUploaded ?? this.isUploaded,
      filmStockName: filmStockName ?? this.filmStockName,
    );
  }
}
