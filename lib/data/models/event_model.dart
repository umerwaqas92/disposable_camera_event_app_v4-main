enum RevealTiming { instant, nextDay, custom }

extension RevealTimingExtension on RevealTiming {
  String get dbValue {
    switch (this) {
      case RevealTiming.instant:
        return 'instant';
      case RevealTiming.nextDay:
        return 'next_day';
      case RevealTiming.custom:
        return 'custom';
    }
  }

  static RevealTiming fromDbValue(String value) {
    switch (value) {
      case 'instant':
        return RevealTiming.instant;
      case 'next_day':
        return RevealTiming.nextDay;
      case 'custom':
        return RevealTiming.custom;
      default:
        return RevealTiming.nextDay;
    }
  }
}

class EventModel {
  final String id;
  final String hostId;
  final String name;
  final String? coverUrl;
  final DateTime startTime;
  final DateTime endTime;
  final RevealTiming revealTiming;
  final DateTime? revealAt;
  final int rollSize;
  final bool allowGuestFolderSelection;
  // This field now stores a comma-separated list of allowed film stocks
  final String filmStockName;
  final String inviteCode;
  final String participantsType;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.hostId,
    required this.name,
    this.coverUrl,
    required this.startTime,
    required this.endTime,
    required this.revealTiming,
    this.revealAt,
    required this.rollSize,
    required this.allowGuestFolderSelection,
    required this.filmStockName,
    required this.inviteCode,
    required this.participantsType,
    required this.createdAt,
  });

  /// Helper to get the list of allowed film stocks
  List<String> get allowedFilmStocks {
    if (filmStockName.isEmpty) return [];
    // Split by comma and trim just in case
    return filmStockName.split(',').map((e) => e.trim()).toList();
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      hostId: json['host_id'],
      name: json['name'],
      coverUrl: json['cover_url'],
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      revealTiming: RevealTimingExtension.fromDbValue(json['reveal_timing']),
      revealAt: json['reveal_at'] != null
          ? DateTime.parse(json['reveal_at'])
          : null,
      rollSize: json['roll_size'],
      allowGuestFolderSelection: json['allow_guest_folder_selection'],
      filmStockName: json['film_stock_name'] ?? 'Vintage 90s',
      inviteCode: json['invite_code'],
      participantsType: json['participants_type'] ?? '0',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'host_id': hostId,
      'name': name,
      'cover_url': coverUrl,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'reveal_timing': revealTiming.dbValue,
      'reveal_at': revealAt?.toIso8601String(),
      'roll_size': rollSize,
      'allow_guest_folder_selection': allowGuestFolderSelection,
      'film_stock_name': filmStockName,
      'invite_code': inviteCode,
      'participants_type': participantsType,
      'created_at': createdAt.toIso8601String(),
    };

    if (id.isNotEmpty) {
      data['id'] = id;
    }

    return data;
  }

  DateTime get computedRevealAt {
    if (revealAt != null) return revealAt!;
    switch (revealTiming) {
      case RevealTiming.instant:
        return endTime;
      case RevealTiming.nextDay:
        return endTime.add(const Duration(days: 1));
      case RevealTiming.custom:
        return endTime; // Should ideally have a value for custom
    }
  }

  bool get isRevealed => DateTime.now().isAfter(computedRevealAt);

  bool get isUpcoming => DateTime.now().isBefore(startTime);

  bool get isCapturing =>
      DateTime.now().isAfter(startTime) && DateTime.now().isBefore(endTime);

  bool get isDeveloping => DateTime.now().isAfter(endTime) && !isRevealed;

  EventModel copyWith({
    String? id,
    String? hostId,
    String? name,
    String? coverUrl,
    DateTime? startTime,
    DateTime? endTime,
    RevealTiming? revealTiming,
    DateTime? revealAt,
    int? rollSize,
    bool? allowGuestFolderSelection,
    String? filmStockName,
    String? inviteCode,
    String? participantsType,
    DateTime? createdAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      hostId: hostId ?? this.hostId,
      name: name ?? this.name,
      coverUrl: coverUrl ?? this.coverUrl,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      revealTiming: revealTiming ?? this.revealTiming,
      revealAt: revealAt ?? this.revealAt,
      rollSize: rollSize ?? this.rollSize,
      allowGuestFolderSelection:
          allowGuestFolderSelection ?? this.allowGuestFolderSelection,
      filmStockName: filmStockName ?? this.filmStockName,
      inviteCode: inviteCode ?? this.inviteCode,
      participantsType: participantsType ?? this.participantsType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
