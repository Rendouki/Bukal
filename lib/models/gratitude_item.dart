import 'package:flutter/material.dart';

import '../theme.dart';

/// A category for gratitude notes, with its own colours and icon.
class GratitudeCategory {
  const GratitudeCategory(this.key, this.label, this.icon, this.soft, this.dark);

  final String key;
  final String label;
  final IconData icon;
  final Color soft;
  final Color dark;
}

const List<GratitudeCategory> kGratitudeCategories = <GratitudeCategory>[
  GratitudeCategory(
    'self',
    'Myself',
    Icons.spa,
    AppColors.selfSoft,
    AppColors.selfDark,
  ),
  GratitudeCategory(
    'people',
    'People & elders',
    Icons.diversity_1,
    AppColors.eldersSoft,
    AppColors.eldersDark,
  ),
  GratitudeCategory(
    'joy',
    'Little joys',
    Icons.wb_sunny,
    Color(0xFFFFE6D5),
    Color(0xFF9A4A12),
  ),
  GratitudeCategory(
    'life',
    'Life & nature',
    Icons.eco_rounded,
    AppColors.lifeSoft,
    AppColors.lifeDark,
  ),
];

GratitudeCategory gratitudeCategoryFor(String key) {
  for (final GratitudeCategory c in kGratitudeCategories) {
    if (c.key == key) return c;
  }
  return kGratitudeCategories[2];
}

/// One line on the Gratitude Wall.
class GratitudeItem {
  const GratitudeItem({
    required this.id,
    required this.text,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String text;
  final String category;
  final DateTime createdAt;

  GratitudeItem copyWith({String? text, String? category}) {
    return GratitudeItem(
      id: id,
      text: text ?? this.text,
      category: category ?? this.category,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'text': text,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GratitudeItem.fromJson(Map<String, dynamic> json) {
    return GratitudeItem(
      id: json['id'] as String,
      text: json['text'] as String,
      category: json['category'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
