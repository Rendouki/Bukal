/// One mood a journal entry can be tagged with.
class Mood {
  const Mood(this.key, this.emoji, this.label);

  final String key;
  final String emoji;
  final String label;
}

const List<Mood> kMoods = <Mood>[
  Mood('radiant', '😊', 'Radiant'),
  Mood('grateful', '🥰', 'Grateful'),
  Mood('calm', '😌', 'Calm'),
  Mood('tired', '😴', 'Tired'),
  Mood('anxious', '😟', 'Anxious'),
  Mood('sad', '😢', 'Sad'),
];

Mood moodFor(String key) {
  for (final Mood m in kMoods) {
    if (m.key == key) return m;
  }
  return kMoods[2];
}

/// A self-love journal entry (the "Create / Read / Update / Delete" record
/// for the Journal module).
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String mood;
  final DateTime createdAt;
  final DateTime updatedAt;

  JournalEntry copyWith({
    String? title,
    String? body,
    String? mood,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      mood: mood ?? this.mood,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'mood': mood,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      mood: json['mood'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
