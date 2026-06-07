enum AgeGroup {
  threeToFive,
  sixToEight,
  nineToTwelve;

  String get storageValue {
    switch (this) {
      case AgeGroup.threeToFive:
        return '3-5';
      case AgeGroup.sixToEight:
        return '6-8';
      case AgeGroup.nineToTwelve:
        return '9-12';
    }
  }

  static AgeGroup? fromStorage(String? value) {
    switch (value) {
      case '3-5':
        return AgeGroup.threeToFive;
      case '6-8':
        return AgeGroup.sixToEight;
      case '9-12':
        return AgeGroup.nineToTwelve;
    }
    return null;
  }
}

class PlanetProgress {
  final int stars;
  final int completedLessons;
  final String? lastLessonId;
  final List<String> stickers;

  const PlanetProgress({
    this.stars = 0,
    this.completedLessons = 0,
    this.lastLessonId,
    this.stickers = const [],
  });

  PlanetProgress copyWith({
    int? stars,
    int? completedLessons,
    String? lastLessonId,
    List<String>? stickers,
  }) {
    return PlanetProgress(
      stars: stars ?? this.stars,
      completedLessons: completedLessons ?? this.completedLessons,
      lastLessonId: lastLessonId ?? this.lastLessonId,
      stickers: stickers ?? this.stickers,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'stars': stars,
      'completedLessons': completedLessons,
      'lastLessonId': lastLessonId,
      'stickers': stickers,
    };
  }

  factory PlanetProgress.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const PlanetProgress();
    return PlanetProgress(
      stars: (map['stars'] as int?) ?? 0,
      completedLessons: (map['completedLessons'] as int?) ?? 0,
      lastLessonId: map['lastLessonId'] as String?,
      stickers:
          (map['stickers'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
    );
  }
}
