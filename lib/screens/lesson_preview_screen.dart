import 'dart:math';

import 'package:flutter/material.dart';

import '../data/content_repository.dart';
import '../data/progress_repository.dart';
import '../domain/models/content_models.dart';

class LessonPreviewScreen extends StatefulWidget {
  const LessonPreviewScreen({
    super.key,
    required this.category,
    required this.lesson,
    required this.mode,
  });

  final Category category;
  final LessonPlan lesson;
  final String mode;

  @override
  State<LessonPreviewScreen> createState() => _LessonPreviewScreenState();
}

class _LessonPreviewScreenState extends State<LessonPreviewScreen> {
  final _contentRepo = ContentRepository();
  final _progressRepo = ProgressRepository();
  late Future<_LessonData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _load();
  }

  Future<_LessonData> _load() async {
    final cards = await _contentRepo.loadItems(widget.lesson.itemsFile);
    final questions = await _contentRepo.loadQuiz(widget.lesson.quizFile);
    return _LessonData(cards: cards, questions: questions);
  }

  Future<void> _markCompleted() async {
    final current = await _progressRepo.loadProgress(widget.category.id);
    final updated = current.copyWith(
      stars: min(3, current.stars + 1),
      completedLessons: current.completedLessons + 1,
      lastLessonId: widget.lesson.id,
    );
    await _progressRepo.saveProgress(widget.category.id, updated);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Progress saved locally.')));
  }

  @override
  Widget build(BuildContext context) {
    final initialTab = widget.mode == 'quiz' ? 1 : 0;

    return FutureBuilder<_LessonData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data ?? const _LessonData();
        return DefaultTabController(
          length: 2,
          initialIndex: initialTab,
          child: Scaffold(
            appBar: AppBar(
              title: Text(widget.lesson.title),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Learn cards'),
                  Tab(text: 'Quiz peek'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _LearnList(cards: data.cards),
                _QuizList(questions: data.questions),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: ElevatedButton.icon(
                  onPressed: _markCompleted,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.star),
                  label: const Text(
                    'Mark lesson done (offline save)',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LearnList extends StatelessWidget {
  const _LearnList({required this.cards});

  final List<LearningCard> cards;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const Center(
        child: Text('No cards found. Add items in assets/content.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardThumbnail(image: card.image, label: card.text),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.text ?? card.sentence ?? 'Card',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (card.example != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        card.example!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                    if (card.sentence != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        card.sentence!,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                    if (card.cloze != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        card.cloze!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuizList extends StatelessWidget {
  const _QuizList({required this.questions});

  final List<QuizQuestion> questions;

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return const Center(
        child: Text('No questions. Fill quizzes in assets/content.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: questions.length,
      itemBuilder: (context, index) {
        final question = questions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question.prompt,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: question.choices
                    .map(
                      (choice) => Chip(
                        label: Text(choice.text ?? choice.id),
                        avatar: choice.image != null
                            ? CircleAvatar(
                                backgroundColor: Colors.grey.shade200,
                                child: _SmallImage(choice.image!),
                              )
                            : null,
                      ),
                    )
                    .toList(),
              ),
              if (question.answer != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Answer: ${question.answer}',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (question.answerOrder != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Order: ${question.answerOrder!.join(' → ')}',
                  style: TextStyle(
                    color: Colors.blueGrey.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CardThumbnail extends StatelessWidget {
  const _CardThumbnail({this.image, this.label});

  final String? image;
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return _PlaceholderThumb(label: label);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Image.asset(
          image!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _PlaceholderThumb(label: label),
        ),
      ),
    );
  }
}

class _PlaceholderThumb extends StatelessWidget {
  const _PlaceholderThumb({this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Center(
        child: Text(
          label != null && label!.isNotEmpty ? label![0] : '?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _SmallImage extends StatelessWidget {
  const _SmallImage(this.path);

  final String path;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: 24,
      height: 24,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.image_not_supported),
    );
  }
}

class _LessonData {
  final List<LearningCard> cards;
  final List<QuizQuestion> questions;

  const _LessonData({this.cards = const [], this.questions = const []});
}
