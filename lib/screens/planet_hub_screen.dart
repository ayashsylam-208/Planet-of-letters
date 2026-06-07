import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/content_repository.dart';
import '../data/progress_repository.dart';
import '../domain/models/content_models.dart';
import '../domain/models/progress_models.dart';
import 'lesson_preview_screen.dart';

class PlanetHubScreen extends StatefulWidget {
  const PlanetHubScreen({
    super.key,
    required this.category,
    required this.ageGroup,
  });

  final Category category;
  final AgeGroup ageGroup;

  @override
  State<PlanetHubScreen> createState() => _PlanetHubScreenState();
}

class _PlanetHubScreenState extends State<PlanetHubScreen> {
  final _contentRepo = ContentRepository();
  final _progressRepo = ProgressRepository();
  late Future<List<LessonPlan>> _lessonsFuture;
  late Future<PlanetProgress> _progressFuture;

  @override
  void initState() {
    super.initState();
    _lessonsFuture = _contentRepo.loadLessons(widget.category.lessonsFile);
    _progressFuture = _progressRepo.loadProgress(widget.category.id);
  }

  Future<void> _refreshProgress() async {
    setState(() {
      _progressFuture = _progressRepo.loadProgress(widget.category.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final accentStart = _parseColor(widget.category.accentStart);
    final accentEnd = _parseColor(widget.category.accentEnd);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.title),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [accentStart, accentEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              FutureBuilder<PlanetProgress>(
                future: _progressFuture,
                builder: (context, snapshot) {
                  final progress = snapshot.data ?? const PlanetProgress();
                  return _PlanetHeader(
                    progress: progress,
                    ageGroup: widget.ageGroup,
                  );
                },
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: FutureBuilder<List<LessonPlan>>(
                    future: _lessonsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final lessons = snapshot.data ?? [];
                      return ListView.separated(
                        itemCount: lessons.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final lesson = lessons[index];
                          return _LessonCard(
                            lesson: lesson,
                            index: index,
                            onOpen: (mode) async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => LessonPreviewScreen(
                                    category: widget.category,
                                    lesson: lesson,
                                    mode: mode,
                                  ),
                                ),
                              );
                              await _refreshProgress();
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanetHeader extends StatelessWidget {
  const _PlanetHeader({required this.progress, required this.ageGroup});

  final PlanetProgress progress;
  final AgeGroup ageGroup;

  @override
  Widget build(BuildContext context) {
    final stars = progress.stars.clamp(0, 3);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level: ${_labelForAge(ageGroup)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${progress.completedLessons} lessons finished',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: List.generate(
              3,
              (i) => Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.star,
                  color: i < stars ? Colors.yellow.shade300 : Colors.white24,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _labelForAge(AgeGroup group) {
    switch (group) {
      case AgeGroup.threeToFive:
        return '3-5';
      case AgeGroup.sixToEight:
        return '6-8';
      case AgeGroup.nineToTwelve:
        return '9-12';
    }
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.index,
    required this.onOpen,
  });

  final LessonPlan lesson;
  final int index;
  final void Function(String mode) onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level ${lesson.level} • ${lesson.durationMinutes} mins',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  lesson.recommendedActivity,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.indigo,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
                children: [
                  Expanded(
                    child: _LessonActionButton(
                      label: 'Learn',
                      icon: Icons.book_outlined,
                      onTap: () => onOpen('learn'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _LessonActionButton(
                      label: 'Play',
                      icon: Icons.videogame_asset,
                      onTap: () => onOpen('play'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _LessonActionButton(
                      label: 'Quiz',
                      icon: Icons.quiz_outlined,
                      onTap: () => onOpen('quiz'),
                    ),
                  ),
                ],
              )
              .animate()
              .fadeIn(duration: 200.ms, delay: (index * 40).ms)
              .slideY(begin: 0.05, curve: Curves.easeOut),
        ],
      ),
    );
  }
}

class _LessonActionButton extends StatelessWidget {
  const _LessonActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        side: BorderSide(color: Colors.indigo.shade100),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

Color _parseColor(String hex) {
  final cleaned = hex.replaceAll('#', '');
  final value = int.tryParse(cleaned, radix: 16) ?? 0xFFFFFF;
  return Color(0xFF000000 | value);
}
