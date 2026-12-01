import 'dart:convert';
import 'dart:typed_data';

class Plant {
  final String id;
  final String name;
  final String type;
  final String wateringSchedule;
  final String sunlight;
  final String description;
  final String? imageUrl;
  final Uint8List? imageBytes;

  final int wateringIntervalDays;
  final DateTime? lastWateredAt;

  const Plant({
    required this.id,
    required this.name,
    required this.type,
    required this.wateringSchedule,
    required this.sunlight,
    required this.description,
    this.imageUrl,
    this.imageBytes,
    this.wateringIntervalDays = 7,
    this.lastWateredAt,
  });

  DateTime? get nextWateringDate {
    if (lastWateredAt == null) return null;

    return lastWateredAt!.add(
      Duration(days: wateringIntervalDays),
    );
  }

  bool get isWateringDue {
    final nextDate = nextWateringDate;

    if (nextDate == null) return false;

    final today = DateTime.now();

    return !nextDate.isAfter(
      DateTime(today.year, today.month, today.day),
    );
  }

  Plant copyWith({
    String? imageUrl,
    String? wateringSchedule,
    Uint8List? imageBytes,
    int? wateringIntervalDays,
    DateTime? lastWateredAt,
  }) {
    return Plant(
      id: id,
      name: name,
      type: type,
      wateringSchedule:
          wateringSchedule ?? this.wateringSchedule,
      sunlight: sunlight,
      description: description,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBytes: imageBytes ?? this.imageBytes,
      wateringIntervalDays:
          wateringIntervalDays ?? this.wateringIntervalDays,
      lastWateredAt: lastWateredAt ?? this.lastWateredAt,
    );
  }

  // Convert plant into JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'wateringSchedule': wateringSchedule,
      'sunlight': sunlight,
      'description': description,
      'imageUrl': imageUrl,
      'imageBytes': imageBytes != null
          ? base64Encode(imageBytes!)
          : null,
      'wateringIntervalDays': wateringIntervalDays,
      'lastWateredAt': lastWateredAt?.toIso8601String(),
    };
  }

  // Restore plant from saved JSON
  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      wateringSchedule: json['wateringSchedule'] as String,
      sunlight: json['sunlight'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String?,
      imageBytes: json['imageBytes'] != null
          ? base64Decode(json['imageBytes'] as String)
          : null,
      wateringIntervalDays:
          json['wateringIntervalDays'] as int? ?? 7,
      lastWateredAt: json['lastWateredAt'] != null
          ? DateTime.parse(json['lastWateredAt'] as String)
          : null,
    );
  }
}
