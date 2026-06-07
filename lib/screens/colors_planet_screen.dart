import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/sound_service.dart';

class ColorsPlanetScreen extends StatefulWidget {
  const ColorsPlanetScreen({super.key});

  @override
  State<ColorsPlanetScreen> createState() => _ColorsPlanetScreenState();
}

class _ColorsPlanetScreenState extends State<ColorsPlanetScreen> {
  int _selectedTopicIndex = 0;
  int _selectedExampleIndex = 0;

  final Random _rnd = Random();
  late final List<_ColorQuizCandidate> _quizUniverse;
  List<_ColorQuizCandidate> _quizBag = [];
  int _quizBagPointer = 0;
  int _quizQuestionIndex = 0;
  final int _quizTotal = 10;
  bool _quizCelebrate = false;
  bool _quizDone = false;
  bool _quizLocked = false;
  _ColorQuizQuestion? _quizQuestion;

  _ColorTopic get _topic => _colorTopics[_selectedTopicIndex];
  _ColorExample get _example => _topic.examples[_selectedExampleIndex];

  @override
  void initState() {
    super.initState();
    _quizUniverse = _buildQuizUniverse();
  }

  List<_ColorQuizCandidate> _buildQuizUniverse() {
    final list = <_ColorQuizCandidate>[];
    for (var topicIndex = 0; topicIndex < _colorTopics.length; topicIndex++) {
      final topic = _colorTopics[topicIndex];
      for (
        var exampleIndex = 0;
        exampleIndex < topic.examples.length;
        exampleIndex++
      ) {
        list.add(
          _ColorQuizCandidate(
            topicIndex: topicIndex,
            exampleIndex: exampleIndex,
          ),
        );
      }
    }
    return list;
  }

  Future<void> _playSound(String? fileName) async {
    if (fileName == null || fileName.isEmpty) {
      await SoundService.playUiTap();
      return;
    }
    try {
      await SoundService.playColorSound(fileName);
    } catch (_) {
      await SoundService.playUiTap();
    }
  }

  Future<void> _selectTopic(int index) async {
    setState(() {
      _selectedTopicIndex = index;
      _selectedExampleIndex = 0;
    });
    await _playSound(_topic.baseSound ?? _example.soundFile);
  }

  Future<void> _selectExample(int index) async {
    setState(() {
      _selectedExampleIndex = index;
    });
    await _playSound(_example.soundFile);
  }

  void _resetQuizBag() {
    _quizBag = List<_ColorQuizCandidate>.from(_quizUniverse)..shuffle(_rnd);
    _quizBagPointer = 0;
  }

  _ColorQuizCandidate _nextCandidateFromBag() {
    if (_quizBag.isEmpty || _quizBagPointer >= _quizBag.length) {
      _resetQuizBag();
    }
    return _quizBag[_quizBagPointer++];
  }

  List<_ColorQuizOption> _buildQuizOptions(
    _ColorQuizCandidate correctCandidate,
  ) {
    final wrongPool =
        _quizUniverse
            .where(
              (candidate) =>
                  candidate.topicIndex != correctCandidate.topicIndex,
            )
            .toList()
          ..shuffle(_rnd);

    final wrongCandidates = <_ColorQuizCandidate>[];
    final used = <String>{
      '${correctCandidate.topicIndex}-${correctCandidate.exampleIndex}',
    };

    for (final candidate in wrongPool) {
      final key = '${candidate.topicIndex}-${candidate.exampleIndex}';
      if (used.add(key)) {
        wrongCandidates.add(candidate);
      }
      if (wrongCandidates.length == 2) {
        break;
      }
    }

    if (wrongCandidates.length < 2) {
      final fallback =
          _quizUniverse
              .where(
                (candidate) =>
                    !(candidate.topicIndex == correctCandidate.topicIndex &&
                        candidate.exampleIndex ==
                            correctCandidate.exampleIndex),
              )
              .toList()
            ..shuffle(_rnd);
      for (final candidate in fallback) {
        final key = '${candidate.topicIndex}-${candidate.exampleIndex}';
        if (used.add(key)) {
          wrongCandidates.add(candidate);
        }
        if (wrongCandidates.length == 2) {
          break;
        }
      }
    }

    final options = <_ColorQuizOption>[
      _ColorQuizOption(candidate: correctCandidate, isCorrect: true),
      for (final candidate in wrongCandidates.take(2))
        _ColorQuizOption(candidate: candidate, isCorrect: false),
    ]..shuffle(_rnd);

    return options;
  }

  void _prepareNextQuizQuestion() {
    final correctCandidate = _nextCandidateFromBag();
    _quizQuestion = _ColorQuizQuestion(
      correct: correctCandidate,
      options: _buildQuizOptions(correctCandidate),
    );
  }

  Future<void> _handleQuizAnswer(_ColorQuizOption option) async {
    if (_quizLocked || _quizDone || _quizQuestion == null) {
      return;
    }

    _quizLocked = true;

    try {
      if (option.isCorrect) {
        await SoundService.playOverlayEffect(
          'sounds/numbers/mixkit-correct-answer-reward-952.wav',
        );

        if (!mounted) return;
        setState(() {
          _quizCelebrate = true;
        });
        await Future.delayed(const Duration(milliseconds: 420));

        if (!mounted) return;
        setState(() {
          _quizCelebrate = false;
          _quizQuestionIndex += 1;
          if (_quizQuestionIndex >= _quizTotal) {
            _quizDone = true;
          } else {
            _prepareNextQuizQuestion();
          }
        });
      } else {
        await SoundService.playOverlayEffect(
          'sounds/numbers/mixkit-wrong-electricity-buzz-955.wav',
        );
      }
    } finally {
      _quizLocked = false;
    }
  }

  Future<void> _openQuizSheet() async {
    await SoundService.playUiTap();
    setState(() {
      _quizQuestionIndex = 0;
      _quizDone = false;
      _quizCelebrate = false;
      _quizLocked = false;
      _resetQuizBag();
      _prepareNextQuizQuestion();
    });

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            Future<void> answer(_ColorQuizOption option) async {
              await _handleQuizAnswer(option);
              modalSetState(() {});
            }

            void restart() {
              setState(() {
                _quizQuestionIndex = 0;
                _quizDone = false;
                _quizCelebrate = false;
                _quizLocked = false;
                _resetQuizBag();
                _prepareNextQuizQuestion();
              });
              modalSetState(() {});
            }

            return _ColorPracticeSheet(
              celebrate: _quizCelebrate,
              isDone: _quizDone,
              isLocked: _quizLocked,
              questionIndex: _quizQuestionIndex,
              total: _quizTotal,
              question: _quizQuestion,
              onAnswer: answer,
              onRestart: restart,
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        );
      },
    );

    if (!mounted) return;
    setState(() {
      _quizCelebrate = false;
      _quizLocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topic = _topic;
    final example = _example;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Colors'),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1227), Color(0xFF0E1A36)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedCardDelegate(
                  minHeight: 330,
                  maxHeight: 340,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: _SelectedExampleCard(
                      topic: topic,
                      example: example,
                      onReplay: () => _playSound(example.soundFile),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Text(
                    'Choose a color',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (var i = 0; i < _colorTopics.length; i++)
                        _ColorChip(
                          topic: _colorTopics[i],
                          selected: i == _selectedTopicIndex,
                          onTap: () => _selectTopic(i),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6FA8FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _openQuizSheet,
                    icon: const Icon(Icons.emoji_events_outlined, size: 22),
                    label: const Text(
                      'Color Quiz :)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Text(
                    'Tap an item',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = topic.examples[index];
                    return _ExampleCard(
                          item: item,
                          accent: topic.accent,
                          selected: index == _selectedExampleIndex,
                          onTap: () => _selectExample(index),
                        )
                        .animate()
                        .fadeIn(duration: 180.ms, delay: (index * 16).ms)
                        .scale(
                          begin: const Offset(0.97, 0.97),
                          duration: 190.ms,
                          curve: Curves.easeOutBack,
                        );
                  }, childCount: topic.examples.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.92,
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

class _SelectedExampleCard extends StatelessWidget {
  const _SelectedExampleCard({
    required this.topic,
    required this.example,
    required this.onReplay,
  });

  final _ColorTopic topic;
  final _ColorExample example;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withAlpha(18),
        border: Border.all(color: Colors.white.withAlpha(44)),
        boxShadow: [
          BoxShadow(
            color: topic.accent.withAlpha(52),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: topic.accent.withAlpha(230),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.palette, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${topic.name} Color',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onReplay,
                icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: topic.accent.withAlpha(28),
                border: Border.all(color: Colors.white.withAlpha(32)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  example.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            example.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            example.sentence,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.topic,
    required this.selected,
    required this.onTap,
  });

  final _ColorTopic topic;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? topic.accent.withAlpha(230)
                : Colors.white.withAlpha(18),
            border: Border.all(
              color: selected ? Colors.white : Colors.white24,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: topic.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white54),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                topic.name,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.item,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final _ColorExample item;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? Colors.white.withAlpha(26)
              : Colors.white.withAlpha(14),
          border: Border.all(
            color: selected ? Colors.white70 : Colors.white24,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withAlpha(45),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  item.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.image_not_supported,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorPracticeSheet extends StatelessWidget {
  const _ColorPracticeSheet({
    required this.celebrate,
    required this.isDone,
    required this.isLocked,
    required this.questionIndex,
    required this.total,
    required this.question,
    required this.onAnswer,
    required this.onRestart,
    required this.onClose,
  });

  final bool celebrate;
  final bool isDone;
  final bool isLocked;
  final int questionIndex;
  final int total;
  final _ColorQuizQuestion? question;
  final ValueChanged<_ColorQuizOption> onAnswer;
  final VoidCallback onRestart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final currentQuestion = question;
    final correctTopic = currentQuestion == null
        ? null
        : _colorTopics[currentQuestion.correct.topicIndex];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 14,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.quiz_rounded, color: Color(0xFF1C2D4A)),
                      const SizedBox(width: 8),
                      const Text(
                        'Color Quiz',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Color(0xFF1C2D4A),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: onClose,
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.help_outline, color: Color(0xFF1C2D4A)),
                      const SizedBox(width: 8),
                      Text(
                        'Question ${questionIndex + 1} / $total',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!isDone &&
                      currentQuestion != null &&
                      correctTopic != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F8FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: correctTopic.accent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tap the ${correctTopic.name.toLowerCase()} item.',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1C2D4A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final tileWidth = (constraints.maxWidth - 12) / 2;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final option in currentQuestion.options)
                              SizedBox(
                                width: tileWidth,
                                child: _ColorQuizOptionCard(
                                  option: option,
                                  onTap: isLocked
                                      ? null
                                      : () => onAnswer(option),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 280),
                      opacity: celebrate ? 1 : 0,
                      child: celebrate
                          ? Row(
                              children: const [
                                Icon(
                                  Icons.auto_awesome,
                                  color: Color(0xFF1EC28B),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Great answer!',
                                  style: TextStyle(
                                    color: Color(0xFF1C2D4A),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ] else if (isDone) ...[
                    const SizedBox(height: 14),
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.celebration,
                            color: Color(0xFF1EC28B),
                            size: 36,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Awesome! You finished 10 color questions!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF1C2D4A),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              OutlinedButton(
                                onPressed: onClose,
                                child: const Text('Close'),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6FA8FF),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: onRestart,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Play again'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorQuizOptionCard extends StatelessWidget {
  const _ColorQuizOptionCard({required this.option, required this.onTap});

  final _ColorQuizOption option;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final topic = _colorTopics[option.candidate.topicIndex];
    final example = topic.examples[option.candidate.exampleIndex];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: topic.accent.withAlpha(170), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F8FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    example.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported,
                      color: Colors.black45,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              example.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF1C2D4A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedCardDelegate extends SliverPersistentHeaderDelegate {
  _PinnedCardDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _PinnedCardDelegate oldDelegate) {
    return oldDelegate.minHeight != minHeight ||
        oldDelegate.maxHeight != maxHeight ||
        oldDelegate.child != child;
  }
}

class _ColorTopic {
  const _ColorTopic({
    required this.name,
    required this.accent,
    required this.baseImage,
    required this.examples,
    this.baseSound,
  });

  final String name;
  final Color accent;
  final String baseImage;
  final String? baseSound;
  final List<_ColorExample> examples;
}

class _ColorExample {
  const _ColorExample({
    required this.title,
    required this.sentence,
    required this.imagePath,
    this.soundFile,
  });

  final String title;
  final String sentence;
  final String imagePath;
  final String? soundFile;
}

class _ColorQuizCandidate {
  const _ColorQuizCandidate({
    required this.topicIndex,
    required this.exampleIndex,
  });

  final int topicIndex;
  final int exampleIndex;
}

class _ColorQuizOption {
  const _ColorQuizOption({required this.candidate, required this.isCorrect});

  final _ColorQuizCandidate candidate;
  final bool isCorrect;
}

class _ColorQuizQuestion {
  const _ColorQuizQuestion({required this.correct, required this.options});

  final _ColorQuizCandidate correct;
  final List<_ColorQuizOption> options;
}

const _colorTopics = [
  _redTopic,
  _blueTopic,
  _greenTopic,
  _yellowTopic,
  _orangeTopic,
  _purpleTopic,
  _pinkTopic,
  _brownTopic,
  _blackTopic,
  _whiteTopic,
  _grayTopic,
  _goldTopic,
];

const _ColorTopic _redTopic = _ColorTopic(
  name: 'Red',
  accent: Color(0xFFE94B4B),
  baseImage: 'assets/images/colors/Red/red.png',
  baseSound: 'redsound.mp3',
  examples: [
    _ColorExample(
      title: 'Apple',
      sentence: 'The apple is red.',
      imagePath: 'assets/images/colors/Red/Apple.png',
      soundFile: 'Apple (2).mp3',
    ),
    _ColorExample(
      title: 'Strawberry',
      sentence: 'The strawberry is red.',
      imagePath: 'assets/images/colors/Red/strawberry.png',
      soundFile: 'Strawberry.mp3',
    ),
    _ColorExample(
      title: 'Tomato',
      sentence: 'The tomato is red.',
      imagePath: 'assets/images/colors/Red/tomato.png',
      soundFile: 'Tomato.mp3',
    ),
    _ColorExample(
      title: 'Heart',
      sentence: 'The heart is red.',
      imagePath: 'assets/images/colors/Red/heartred.png',
      soundFile: 'Heart.mp3',
    ),
    _ColorExample(
      title: 'Fire truck',
      sentence: 'The fire truck is red.',
      imagePath: 'assets/images/colors/Red/firetruckred.png',
      soundFile: 'Fire_truck.mp3',
    ),
    _ColorExample(
      title: 'Rose',
      sentence: 'The rose is red.',
      imagePath: 'assets/images/colors/Red/rosered.png',
      soundFile: 'Rose.mp3',
    ),
  ],
);

const _ColorTopic _blueTopic = _ColorTopic(
  name: 'Blue',
  accent: Color(0xFF4A8BFF),
  baseImage: 'assets/images/colors/Blue/blue.png',
  baseSound: 'bluesound.mp3',
  examples: [
    _ColorExample(
      title: 'Sky',
      sentence: 'The sky is blue.',
      imagePath: 'assets/images/colors/Blue/skyblue.jpg',
      soundFile: 'skyblue.mp3',
    ),
    _ColorExample(
      title: 'Ocean',
      sentence: 'The ocean is blue.',
      imagePath: 'assets/images/colors/Blue/oceanblue.jpg',
      soundFile: 'ocean blue.mp3',
    ),
    _ColorExample(
      title: 'Blueberry',
      sentence: 'The blueberry is blue.',
      imagePath: 'assets/images/colors/Blue/blueberry_blue.png',
      soundFile: 'blueberryblue.mp3',
    ),
    _ColorExample(
      title: 'Balloon',
      sentence: 'The balloon is blue.',
      imagePath: 'assets/images/colors/Blue/ballonblue.png',
      soundFile: 'balloonblue.mp3',
    ),
    _ColorExample(
      title: 'Fish',
      sentence: 'The fish is blue.',
      imagePath: 'assets/images/colors/Blue/fish.png',
      soundFile: 'fishblue.mp3',
    ),
    _ColorExample(
      title: 'Shirt',
      sentence: 'The shirt is blue.',
      imagePath: 'assets/images/colors/Blue/shirt.png',
      soundFile: 'shirtblue.mp3',
    ),
  ],
);

const _ColorTopic _greenTopic = _ColorTopic(
  name: 'Green',
  accent: Color(0xFF4CBF76),
  baseImage: 'assets/images/colors/green/green.png',
  baseSound: 'greensound.mp3',
  examples: [
    _ColorExample(
      title: 'Grass',
      sentence: 'The grass is green.',
      imagePath: 'assets/images/colors/green/grass.png',
      soundFile: 'grass green.mp3',
    ),
    _ColorExample(
      title: 'Leaf',
      sentence: 'The leaf is green.',
      imagePath: 'assets/images/colors/green/leaf.png',
      soundFile: 'leafgreen.mp3',
    ),
    _ColorExample(
      title: 'Frog',
      sentence: 'The frog is green.',
      imagePath: 'assets/images/colors/green/frog.png',
      soundFile: 'froggreen.mp3',
    ),
    _ColorExample(
      title: 'Cucumber',
      sentence: 'The cucumber is green.',
      imagePath: 'assets/images/colors/green/cucumber.png',
      soundFile: 'cucumbergreen.mp3',
    ),
    _ColorExample(
      title: 'Tree',
      sentence: 'The tree is green.',
      imagePath: 'assets/images/colors/green/tree.png',
      soundFile: 'treegreen.mp3',
    ),
    _ColorExample(
      title: 'Pear',
      sentence: 'The pear is green.',
      imagePath: 'assets/images/colors/green/pear.png',
      soundFile: 'peargreen.mp3',
    ),
  ],
);

const _ColorTopic _yellowTopic = _ColorTopic(
  name: 'Yellow',
  accent: Color(0xFFF2C94C),
  baseImage: 'assets/images/colors/yellow/yellow.png',
  baseSound: 'yellowsound.mp3',
  examples: [
    _ColorExample(
      title: 'Sun',
      sentence: 'The sun is yellow.',
      imagePath: 'assets/images/colors/yellow/sun.png',
      soundFile: 'sunyellow.mp3',
    ),
    _ColorExample(
      title: 'Banana',
      sentence: 'The banana is yellow.',
      imagePath: 'assets/images/colors/yellow/banana.png',
      soundFile: 'bananayellow.mp3',
    ),
    _ColorExample(
      title: 'Lemon',
      sentence: 'The lemon is yellow.',
      imagePath: 'assets/images/colors/yellow/lemon.png',
      soundFile: 'lemonyellow.mp3',
    ),
    _ColorExample(
      title: 'Duck',
      sentence: 'The duck is yellow.',
      imagePath: 'assets/images/colors/yellow/duck.png',
      soundFile: 'duckyellow.mp3',
    ),
    _ColorExample(
      title: 'Star',
      sentence: 'The star is yellow.',
      imagePath: 'assets/images/colors/yellow/star.png',
      soundFile: 'staryellow.mp3',
    ),
    _ColorExample(
      title: 'Corn',
      sentence: 'The corn is yellow.',
      imagePath: 'assets/images/colors/yellow/corn.png',
      soundFile: 'cornyellow.mp3',
    ),
  ],
);

const _ColorTopic _orangeTopic = _ColorTopic(
  name: 'Orange',
  accent: Color(0xFFF79D4C),
  baseImage: 'assets/images/colors/orange/orange.png',
  examples: [
    _ColorExample(
      title: 'Orange',
      sentence: 'The orange is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
    _ColorExample(
      title: 'Carrot',
      sentence: 'The carrot is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
    _ColorExample(
      title: 'Pumpkin',
      sentence: 'The pumpkin is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
    _ColorExample(
      title: 'Tiger',
      sentence: 'The tiger is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
    _ColorExample(
      title: 'Sunset',
      sentence: 'The sunset is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
    _ColorExample(
      title: 'Fox',
      sentence: 'The fox is orange.',
      imagePath: 'assets/images/colors/orange/orange.png',
    ),
  ],
);

const _ColorTopic _purpleTopic = _ColorTopic(
  name: 'Purple',
  accent: Color(0xFF9B6BFF),
  baseImage: 'assets/images/colors/purple/purple.png',
  baseSound: 'purplesound.mp3',
  examples: [
    _ColorExample(
      title: 'Grapes',
      sentence: 'The grapes are purple.',
      imagePath: 'assets/images/colors/purple/grapes.png',
      soundFile: 'grapespurple.mp3',
    ),
    _ColorExample(
      title: 'Eggplant',
      sentence: 'The eggplant is purple.',
      imagePath: 'assets/images/colors/purple/eggplant.png',
      soundFile: 'eggplantpurple.mp3',
    ),
    _ColorExample(
      title: 'Butterfly',
      sentence: 'The butterfly is purple.',
      imagePath: 'assets/images/colors/purple/butterfly.png',
      soundFile: 'butterflypurple.mp3',
    ),
    _ColorExample(
      title: 'Flower',
      sentence: 'The flower is purple.',
      imagePath: 'assets/images/colors/purple/Flower.png',
      soundFile: 'flower purple.mp3',
    ),
    _ColorExample(
      title: 'Balloon',
      sentence: 'The balloon is purple.',
      imagePath: 'assets/images/colors/purple/balloon.png',
      soundFile: 'balloonpurple.mp3',
    ),
    _ColorExample(
      title: 'Shirt',
      sentence: 'The shirt is purple.',
      imagePath: 'assets/images/colors/purple/shirtpurple.png',
      soundFile: 'shirt purple.mp3',
    ),
  ],
);

const _ColorTopic _pinkTopic = _ColorTopic(
  name: 'Pink',
  accent: Color(0xFFFF7FB5),
  baseImage: 'assets/images/colors/pink/pink.png',
  baseSound: 'pinksound.mp3',
  examples: [
    _ColorExample(
      title: 'Flamingo',
      sentence: 'The flamingo is pink.',
      imagePath: 'assets/images/colors/pink/Flamingo.png',
      soundFile: 'flamingo pink.mp3',
    ),
    _ColorExample(
      title: 'Pig',
      sentence: 'The pig is pink.',
      imagePath: 'assets/images/colors/pink/pig.png',
      soundFile: 'pig pink.mp3',
    ),
    _ColorExample(
      title: 'Flower',
      sentence: 'The flower is pink.',
      imagePath: 'assets/images/colors/pink/flowerpink.png',
      soundFile: 'flowepink.mp3',
    ),
    _ColorExample(
      title: 'Cotton candy',
      sentence: 'The cotton candy is pink.',
      imagePath: 'assets/images/colors/pink/cottoncandy.png',
      soundFile: 'cotton_candypink.mp3',
    ),
    _ColorExample(
      title: 'Strawberry ice cream',
      sentence: 'The ice cream is pink.',
      imagePath: 'assets/images/colors/pink/icecream.png',
      soundFile: 'ice_creampink.mp3',
    ),
    _ColorExample(
      title: 'Gift',
      sentence: 'The gift is pink.',
      imagePath: 'assets/images/colors/pink/gift.png',
      soundFile: 'giftpink.mp3',
    ),
  ],
);

const _ColorTopic _brownTopic = _ColorTopic(
  name: 'Brown',
  accent: Color(0xFFA17652),
  baseImage:
      'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 12_30_09 AM.png',
  examples: [
    _ColorExample(
      title: 'Chocolate',
      sentence: 'The chocolate is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 12_30_09 AM.png',
    ),
    _ColorExample(
      title: 'Bear',
      sentence: 'The bear is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 12_36_19 AM.png',
    ),
    _ColorExample(
      title: 'Cookie',
      sentence: 'The cookie is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 12_43_39 AM.png',
    ),
    _ColorExample(
      title: 'Bread',
      sentence: 'The bread is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 01_06_33 AM.png',
    ),
    _ColorExample(
      title: 'Horse',
      sentence: 'The horse is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 01_11_56 AM.png',
    ),
    _ColorExample(
      title: 'Tree trunk',
      sentence: 'The tree trunk is brown.',
      imagePath:
          'assets/images/colors/Brown/ChatGPT Image Feb 16, 2026, 01_15_10 AM.png',
    ),
  ],
);

const _ColorTopic _blackTopic = _ColorTopic(
  name: 'Black',
  accent: Color(0xFF3A3A3A),
  baseImage: 'assets/images/colors/black/black.png',
  baseSound: 'blacksound.mp3',
  examples: [
    _ColorExample(
      title: 'Night',
      sentence: 'The night is black.',
      imagePath: 'assets/images/colors/black/Night.png',
      soundFile: 'nightblack.mp3',
    ),
    _ColorExample(
      title: 'Cat',
      sentence: 'The cat is black.',
      imagePath: 'assets/images/colors/black/Cat.png',
      soundFile: 'catblack.mp3',
    ),
    _ColorExample(
      title: 'Spider',
      sentence: 'The spider is black.',
      imagePath: 'assets/images/colors/black/Spider.png',
      soundFile: 'spiderblack.mp3',
    ),
    _ColorExample(
      title: 'Car',
      sentence: 'The car is black.',
      imagePath: 'assets/images/colors/black/car.png',
      soundFile: 'carblack.mp3',
    ),
    _ColorExample(
      title: 'Hat',
      sentence: 'The hat is black.',
      imagePath: 'assets/images/colors/black/hat.png',
      soundFile: 'hatblack.mp3',
    ),
    _ColorExample(
      title: 'Shoe',
      sentence: 'The shoe is black.',
      imagePath: 'assets/images/colors/black/Shoe.png',
      soundFile: 'shoeblack.mp3',
    ),
  ],
);

const _ColorTopic _whiteTopic = _ColorTopic(
  name: 'White',
  accent: Color(0xFFEDEDED),
  baseImage: 'assets/images/colors/white/white.png',
  baseSound: 'whitesound.mp3',
  examples: [
    _ColorExample(
      title: 'Snow',
      sentence: 'The snow is white.',
      imagePath: 'assets/images/colors/white/snow.png',
      soundFile: 'snowwhite.mp3',
    ),
    _ColorExample(
      title: 'Milk',
      sentence: 'The milk is white.',
      imagePath: 'assets/images/colors/white/Milk.png',
      soundFile: 'milkwhite.mp3',
    ),
    _ColorExample(
      title: 'Cloud',
      sentence: 'The cloud is white.',
      imagePath: 'assets/images/colors/white/Cloud.png',
      soundFile: 'cloudwhite.mp3',
    ),
    _ColorExample(
      title: 'Egg',
      sentence: 'The egg is white.',
      imagePath: 'assets/images/colors/white/Egg.png',
      soundFile: 'eggwhite.mp3',
    ),
    _ColorExample(
      title: 'Sheep',
      sentence: 'The sheep is white.',
      imagePath: 'assets/images/colors/white/Sheep.png',
      soundFile: 'sheepwhite.mp3',
    ),
    _ColorExample(
      title: 'Rabbit',
      sentence: 'The rabbit is white.',
      imagePath: 'assets/images/colors/white/Rabbit.png',
      soundFile: 'rabbitwhite.mp3',
    ),
  ],
);

const _ColorTopic _grayTopic = _ColorTopic(
  name: 'Gray',
  accent: Color(0xFF8F96A3),
  baseImage: 'assets/images/colors/gray/gray.png',
  baseSound: 'graysound.mp3',
  examples: [
    _ColorExample(
      title: 'Elephant',
      sentence: 'The elephant is gray.',
      imagePath: 'assets/images/colors/gray/Elephant.png',
      soundFile: 'elephentgray.mp3',
    ),
    _ColorExample(
      title: 'Rock',
      sentence: 'The rock is gray.',
      imagePath: 'assets/images/colors/gray/Rock.png',
      soundFile: 'rockgray.mp3',
    ),
    _ColorExample(
      title: 'Mouse',
      sentence: 'The mouse is gray.',
      imagePath: 'assets/images/colors/gray/Mouse.png',
      soundFile: 'mousegray.mp3',
    ),
    _ColorExample(
      title: 'Cloud',
      sentence: 'The cloud is gray.',
      imagePath: 'assets/images/colors/gray/Cloud.png',
      soundFile: 'cloudgray.mp3',
    ),
    _ColorExample(
      title: 'Car',
      sentence: 'The car is gray.',
      imagePath: 'assets/images/colors/gray/car.png',
      soundFile: 'cargray.mp3',
    ),
    _ColorExample(
      title: 'Shark',
      sentence: 'The shark is gray.',
      imagePath: 'assets/images/colors/gray/shark.png',
      soundFile: 'sharkgray.mp3',
    ),
  ],
);

const _ColorTopic _goldTopic = _ColorTopic(
  name: 'Gold',
  accent: Color(0xFFF4C05E),
  baseImage: 'assets/images/colors/gold/gold.png',
  baseSound: 'goldsound.mp3',
  examples: [
    _ColorExample(
      title: 'Crown',
      sentence: 'The crown is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 03_26_15 AM.png',
      soundFile: 'crowngold.mp3',
    ),
    _ColorExample(
      title: 'Coin',
      sentence: 'The coin is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 03_28_55 AM.png',
      soundFile: 'coingold.mp3',
    ),
    _ColorExample(
      title: 'Trophy',
      sentence: 'The trophy is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 03_39_01 AM.png',
      soundFile: 'trophygold.mp3',
    ),
    _ColorExample(
      title: 'Star',
      sentence: 'The star is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 03_42_48 AM.png',
      soundFile: 'stargold.mp3',
    ),
    _ColorExample(
      title: 'Ring',
      sentence: 'The ring is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 03_50_21 AM.png',
      soundFile: 'ringgold.mp3',
    ),
    _ColorExample(
      title: 'Necklace',
      sentence: 'The necklace is gold.',
      imagePath:
          'assets/images/colors/gold/ChatGPT Image Feb 16, 2026, 04_21_49 AM.png',
      soundFile: 'Necklace.mp3',
    ),
  ],
);
