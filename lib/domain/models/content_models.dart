class Category {
  final String id;
  final String title;
  final String icon;
  final String accentStart;
  final String accentEnd;
  final String lessonsFile;
  final String? sticker;
  final String? emoji;

  const Category({
    required this.id,
    required this.title,
    required this.icon,
    required this.accentStart,
    required this.accentEnd,
    required this.lessonsFile,
    this.sticker,
    this.emoji,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String,
      accentStart: json['accentStart'] as String,
      accentEnd: json['accentEnd'] as String,
      lessonsFile: json['lessonsFile'] as String,
      sticker: json['sticker'] as String?,
      emoji: json['emoji'] as String?,
    );
  }
}

class LessonPlan {
  final String id;
  final String title;
  final int level;
  final String itemsFile;
  final String quizFile;
  final String recommendedActivity;
  final int durationMinutes;

  const LessonPlan({
    required this.id,
    required this.title,
    required this.level,
    required this.itemsFile,
    required this.quizFile,
    required this.recommendedActivity,
    required this.durationMinutes,
  });

  factory LessonPlan.fromJson(Map<String, dynamic> json) {
    return LessonPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      level: json['level'] as int,
      itemsFile: json['itemsFile'] as String,
      quizFile: json['quizFile'] as String,
      recommendedActivity: json['recommendedActivity'] as String? ?? 'tap',
      durationMinutes: (json['durationMinutes'] as int?) ?? 3,
    );
  }
}

class LearningCard {
  final String id;
  final String? text;
  final String? image;
  final String? audio;
  final String? example;
  final String? sentence;
  final String? cloze;
  final List<String>? choices;
  final String? answer;
  final int level;

  const LearningCard({
    required this.id,
    required this.level,
    this.text,
    this.image,
    this.audio,
    this.example,
    this.sentence,
    this.cloze,
    this.choices,
    this.answer,
  });

  factory LearningCard.fromJson(Map<String, dynamic> json) {
    final rawChoices = json['choices'];
    List<String>? parsedChoices;
    if (rawChoices is List) {
      parsedChoices = rawChoices.map((e) => e.toString()).toList();
    }

    return LearningCard(
      id: json['id'] as String,
      text: json['text'] as String?,
      image: json['image'] as String?,
      audio: json['audio'] as String?,
      example: json['example'] as String?,
      sentence: json['sentence'] as String?,
      cloze: json['cloze'] as String?,
      choices: parsedChoices,
      answer: json['answer']?.toString(),
      level: (json['level'] as int?) ?? 1,
    );
  }
}

class QuizChoice {
  final String id;
  final String? text;
  final String? image;

  const QuizChoice({required this.id, this.text, this.image});

  factory QuizChoice.fromDynamic(dynamic raw) {
    if (raw is String) {
      return QuizChoice(id: raw, text: raw);
    }

    if (raw is Map<String, dynamic>) {
      return QuizChoice(
        id: raw['id']?.toString() ?? raw['text']?.toString() ?? '',
        text: raw['text']?.toString() ?? raw['id']?.toString(),
        image: raw['image']?.toString(),
      );
    }

    return const QuizChoice(id: '');
  }
}

class QuizQuestion {
  final String id;
  final String type;
  final String prompt;
  final String? audio;
  final List<QuizChoice> choices;
  final String? answer;
  final List<String>? answerOrder;

  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.audio,
    this.choices = const [],
    this.answer,
    this.answerOrder,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawChoices = json['choices'];
    final parsedChoices = <QuizChoice>[];
    if (rawChoices is List) {
      for (final entry in rawChoices) {
        parsedChoices.add(QuizChoice.fromDynamic(entry));
      }
    }

    final orderAnswer = (json['answerOrder'] as List?)
        ?.map((e) => e.toString())
        .toList();

    return QuizQuestion(
      id: json['id'] as String,
      type: json['type'] as String,
      prompt: json['prompt'] as String,
      audio: json['audio'] as String?,
      choices: parsedChoices,
      answer: json['answer']?.toString(),
      answerOrder: orderAnswer,
    );
  }
}
