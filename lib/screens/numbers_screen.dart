import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/sound_service.dart';

class NumbersScreen extends StatefulWidget {
  const NumbersScreen({super.key});

  @override
  State<NumbersScreen> createState() => _NumbersScreenState();
}

class _NumbersScreenState extends State<NumbersScreen> {
  static final _numbers = List<int>.generate(40, (i) => i + 1);
  static const _learnIcons = [
    'star.png',
    'apple.png',
    'balloon.png',
    'flower.png',
    'fish.png',
    'car.png',
    'moon.png',
    'heart_doodle.png',
    'bunny.png',
    'candle.png',
    'cat.png',
    'gift.png',
  ];
  static const _quizIcons = [
    'gift.png',
    'cat.png',
    'apple.png',
    'flower.png',
    'heart_doodle.png',
    'moon.png',
    'bunny.png',
    'candle.png',
    'star.png',
    'balloon.png',
  ];

  int _selectedNumber = 1;
  String _learnIcon = _learnIcons.first;
  int _questionIndex = 0;
  final int _questionTotal = 10;
  List<int> _bag = [];
  int _bagPointer = 0;
  int _quizNumber = 1;
  String _quizIcon = _quizIcons.first;
  List<int> _quizOptions = const [];
  bool _celebrate = false;
  bool _quizDone = false;
  final _rnd = Random();

  @override
  void initState() {
    super.initState();
    _learnIcon = _pickLearnIcon(_selectedNumber);
    _resetBag();
    _nextQuestion();
  }

  void _resetBag() {
    _bag = List<int>.from(_numbers)..shuffle();
    _bagPointer = 0;
  }

  String _pickLearnIcon(int n) {
    final idx = (n - 1) % _learnIcons.length;
    return _learnIcons[idx];
  }

  String _pickQuizIcon(String avoid) {
    final filtered = _quizIcons.where((icon) => icon != avoid).toList();
    return filtered[_rnd.nextInt(filtered.length)];
  }

  List<int> _buildOptions(int n) {
    final set = <int>{n};
    if (n > 1) set.add(n - 1);
    if (n < 40) set.add(n + 1);
    if (set.length < 3) set.add(max(1, n - 2));
    if (set.length < 3) set.add(min(40, n + 2));
    final list = set.toList()..shuffle();
    return list;
  }

  Future<void> _selectNumber(int n) async {
    setState(() {
      _selectedNumber = n;
      _learnIcon = _pickLearnIcon(n);
    });
    await SoundService.playUiTap();
    await SoundService.playNumberSound(n);
  }

  Future<void> _nextQuestion() async {
    if (_bagPointer >= _bag.length) {
      _resetBag();
    }
    final n = _bag[_bagPointer++];
    final quizIcon = _pickQuizIcon(_learnIcon);
    setState(() {
      _quizNumber = n;
      _quizIcon = quizIcon;
      _quizOptions = _buildOptions(n);
    });
  }

  Future<void> _handleAnswer(int value) async {
    await SoundService.playAsset('sounds/numbers/mixkit-light-button-2580.wav');
    final correct = value == _quizNumber;
    if (correct) {
      await SoundService.playOverlayEffect(
        'sounds/numbers/mixkit-correct-answer-reward-952.wav',
      );
      final cheers = ['verygoodbravo.mp3', 'wowbravo.mp3'];
      await Future.delayed(const Duration(milliseconds: 200));
      await SoundService.playOverlayVoiceAndWait(
        'sounds/numbers/${cheers[_rnd.nextInt(cheers.length)]}',
      );
      setState(() => _celebrate = true);
      await Future.delayed(const Duration(milliseconds: 350));
      setState(() {
        _celebrate = false;
        _questionIndex += 1;
        if (_questionIndex >= _questionTotal) {
          _quizDone = true;
        }
      });
      if (_questionIndex < _questionTotal) {
        _nextQuestion();
      }
    } else {
      await SoundService.playOverlayEffect(
        'sounds/numbers/mixkit-wrong-electricity-buzz-955.wav',
      );
      await Future.delayed(const Duration(milliseconds: 150));
      await SoundService.playOverlayVoiceAndWait(
        'sounds/numbers/oppstryagain.mp3',
      );
    }
  }

  Future<void> _openQuizSheet() async {
    await SoundService.playUiTap();
    setState(() {
      _questionIndex = 0;
      _quizDone = false;
      _resetBag();
      _nextQuestion();
    });
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, modalSetState) {
            void refresh() {
              modalSetState(() {});
              setState(() {});
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: _PracticeSheet(
                celebrate: _celebrate,
                isDone: _quizDone,
                questionIndex: _questionIndex,
                total: _questionTotal,
                quizNumber: _quizNumber,
                quizIcon: _quizIcon,
                options: _quizOptions,
                onAnswer: (v) async {
                  await _handleAnswer(v);
                  refresh();
                },
                onRestart: () {
                  setState(() {
                    _questionIndex = 0;
                    _quizDone = false;
                    _celebrate = false;
                    _resetBag();
                    _nextQuestion();
                  });
                  refresh();
                },
                onClose: () {
                  Navigator.of(ctx).pop();
                },
              ),
            );
          },
        );
      },
    );
    if (!mounted) return;
    setState(() {
      _celebrate = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final word = numberNames[_selectedNumber] ?? 'Number';
    double countHeightFor(int count) {
      final rows = (count / 6).ceil();
      final rawHeight = rows * 38.0 + 20;
      return rawHeight.clamp(100, 240);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Numbers'),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F8FF), Color(0xFFE7F5FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _LearnHeaderDelegate(
                  minExtent: 320,
                  maxExtent: 340,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: _LearnCard(
                      number: _selectedNumber,
                      word: word,
                      iconPath: 'assets/images/numbers/$_learnIcon',
                      onSound: () =>
                          SoundService.playNumberSound(_selectedNumber),
                      countHeight: countHeightFor(_selectedNumber),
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
                      'Quiz Time! :)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                sliver: const SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tap a number',
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final n = _numbers[index];
                    final selected = n == _selectedNumber;
                    return _NumberCard(
                          number: n,
                          word: numberNames[n] ?? '',
                          selected: selected,
                          onTap: () => _selectNumber(n),
                        )
                        .animate()
                        .fadeIn(duration: 200.ms, delay: (index * 6).ms)
                        .scale(
                          begin: const Offset(0.96, 0.96),
                          duration: 220.ms,
                          curve: Curves.easeOutBack,
                        );
                  }, childCount: _numbers.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.9,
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

class _LearnCard extends StatelessWidget {
  const _LearnCard({
    required this.number,
    required this.word,
    required this.iconPath,
    required this.onSound,
    required this.countHeight,
  });

  final int number;
  final String word;
  final String iconPath;
  final VoidCallback onSound;
  final double countHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calculate, color: Color(0xFF1C2D4A)),
              const SizedBox(width: 8),
              const Text(
                "Let's learn numbers!",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1C2D4A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '$number',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1C2D4A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1C2D4A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Number $number',
                      style: const TextStyle(
                        color: Colors.black45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onSound,
                icon: const Icon(Icons.volume_up_rounded),
                color: const Color(0xFF1C2D4A),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Count with me!',
            style: TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: countHeight,
            child: Scrollbar(
              thumbVisibility: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Wrap(
                  spacing: 3,
                  runSpacing: 3,
                  children: List.generate(
                    number,
                    (i) => Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Image.asset(iconPath, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeSheet extends StatelessWidget {
  const _PracticeSheet({
    required this.celebrate,
    required this.isDone,
    required this.questionIndex,
    required this.total,
    required this.quizNumber,
    required this.quizIcon,
    required this.options,
    required this.onAnswer,
    required this.onRestart,
    required this.onClose,
  });

  final bool celebrate;
  final bool isDone;
  final int questionIndex;
  final int total;
  final int quizNumber;
  final String quizIcon;
  final List<int> options;
  final ValueChanged<int> onAnswer;
  final VoidCallback onRestart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: 16 + MediaQuery.of(context).padding.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.quiz_rounded, color: Color(0xFF1C2D4A)),
                const SizedBox(width: 8),
                const Text(
                  'Quiz Time',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                const Spacer(),
                TextButton(onPressed: onClose, child: const Text('Close')),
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
            const SizedBox(height: 10),
            if (!isDone) ...[
              SizedBox(
                height: 200,
                child: Scrollbar(
                  thumbVisibility: false,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(
                        quizNumber,
                        (i) => Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Image.asset(
                              'assets/images/numbers/$quizIcon',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: options
                    .map(
                      (opt) => ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6FA8FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => onAnswer(opt),
                        child: Text(
                          '$opt',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 280),
                opacity: celebrate ? 1 : 0,
                child: celebrate
                    ? Row(
                        children: const [
                          Icon(Icons.auto_awesome, color: Color(0xFF1EC28B)),
                          SizedBox(width: 8),
                          Text(
                            'Yay! Great answer!',
                            style: TextStyle(
                              color: Color(0xFF1C2D4A),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ] else ...[
              const SizedBox(height: 16),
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
                      'Awesome! You finished 10 questions!',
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
    );
  }
}

class _NumberCard extends StatelessWidget {
  const _NumberCard({
    required this.number,
    required this.word,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final String word;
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
          color: selected ? const Color(0xFF6FA8FF) : Colors.white,
          border: Border.all(
            color: selected ? const Color(0xFF4E8BE8) : Colors.black12,
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$number',
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF1C2D4A),
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 22,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    word,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF1C2D4A),
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _LearnHeaderDelegate extends SliverPersistentHeaderDelegate {
  _LearnHeaderDelegate({
    required this.minExtent,
    required this.maxExtent,
    required this.child,
  });

  @override
  final double minExtent;
  @override
  final double maxExtent;
  final Widget child;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.transparent, child: child);
  }

  @override
  bool shouldRebuild(covariant _LearnHeaderDelegate oldDelegate) {
    return oldDelegate.child != child ||
        oldDelegate.minExtent != minExtent ||
        oldDelegate.maxExtent != maxExtent;
  }
}

const Map<int, String> numberNames = {
  1: 'One',
  2: 'Two',
  3: 'Three',
  4: 'Four',
  5: 'Five',
  6: 'Six',
  7: 'Seven',
  8: 'Eight',
  9: 'Nine',
  10: 'Ten',
  11: 'Eleven',
  12: 'Twelve',
  13: 'Thirteen',
  14: 'Fourteen',
  15: 'Fifteen',
  16: 'Sixteen',
  17: 'Seventeen',
  18: 'Eighteen',
  19: 'Nineteen',
  20: 'Twenty',
  21: 'Twenty-one',
  22: 'Twenty-two',
  23: 'Twenty-three',
  24: 'Twenty-four',
  25: 'Twenty-five',
  26: 'Twenty-six',
  27: 'Twenty-seven',
  28: 'Twenty-eight',
  29: 'Twenty-nine',
  30: 'Thirty',
  31: 'Thirty-one',
  32: 'Thirty-two',
  33: 'Thirty-three',
  34: 'Thirty-four',
  35: 'Thirty-five',
  36: 'Thirty-six',
  37: 'Thirty-seven',
  38: 'Thirty-eight',
  39: 'Thirty-nine',
  40: 'Forty',
};
