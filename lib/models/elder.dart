import 'package:flutter/material.dart';

/// Choices shown when adding an elder.
const List<String> kRelationships = <String>[
  'Lola',
  'Lolo',
  'Nanay',
  'Tatay',
  'Tita',
  'Tito',
  'Teacher',
  'Neighbor',
  'Other',
];

/// An elder the user wants to honour (grandparent, parent, teacher...).
class Elder {
  const Elder({
    required this.id,
    required this.name,
    required this.relationship,
    required this.admire,
    required this.favorites,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String relationship;

  /// What the user admires about this person (optional text).
  final String admire;

  /// Things this person loves, to inspire thoughtful gestures (optional text).
  final String favorites;
  final DateTime createdAt;

  Elder copyWith({
    String? name,
    String? relationship,
    String? admire,
    String? favorites,
  }) {
    return Elder(
      id: id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      admire: admire ?? this.admire,
      favorites: favorites ?? this.favorites,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'relationship': relationship,
        'admire': admire,
        'favorites': favorites,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Elder.fromJson(Map<String, dynamic> json) {
    return Elder(
      id: json['id'] as String,
      name: json['name'] as String,
      relationship: json['relationship'] as String,
      admire: (json['admire'] as String?) ?? '',
      favorites: (json['favorites'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

/// A kind of respectful action the user can log for an elder.
class ActType {
  const ActType(this.key, this.label, this.icon);

  final String key;
  final String label;
  final IconData icon;
}

const List<ActType> kActTypes = <ActType>[
  ActType('mano', 'Mano po / greeted respectfully', Icons.handshake),
  ActType('visit', 'Visited', Icons.home_rounded),
  ActType('call', 'Called or messaged', Icons.phone_rounded),
  ActType('help', 'Helped with a task', Icons.volunteer_activism),
  ActType('listen', 'Listened to their stories', Icons.record_voice_over_rounded),
  ActType('meal', 'Shared a meal', Icons.restaurant_rounded),
  ActType('gift', 'Gave a gift or pasalubong', Icons.card_giftcard_rounded),
];

ActType actTypeFor(String key) {
  for (final ActType t in kActTypes) {
    if (t.key == key) return t;
  }
  return kActTypes.first;
}

/// One logged act of respect towards an elder.
class RespectAct {
  const RespectAct({
    required this.id,
    required this.elderId,
    required this.type,
    required this.note,
    required this.date,
  });

  final String id;
  final String elderId;
  final String type;
  final String note;
  final DateTime date;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'elderId': elderId,
        'type': type,
        'note': note,
        'date': date.toIso8601String(),
      };

  factory RespectAct.fromJson(Map<String, dynamic> json) {
    return RespectAct(
      id: json['id'] as String,
      elderId: json['elderId'] as String,
      type: json['type'] as String,
      note: (json['note'] as String?) ?? '',
      date: DateTime.parse(json['date'] as String),
    );
  }
}
