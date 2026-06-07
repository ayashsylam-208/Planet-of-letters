import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/letters_data.dart';
import '../services/sound_service.dart';
import 'letter_words_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Planet of Letters'), centerTitle: true),
      body: Container(
        // ✅ خلفية ملونة مسلية
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF3C7), // أصفر فاتح
              Color(0xFFF7F7FF), // أبيض بنفسجي
              Color(0xFFE6F7FF), // أزرق فاتح
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ✅ بانر لطيف فوق
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF7AA2), Color(0xFF8E7CFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 18,
                        color: Colors.black12,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Text('🪐', style: TextStyle(fontSize: 34)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tap a letter to learn words!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Icon(Icons.auto_awesome, color: Colors.white),
                    ],
                  ),
                ).animate().fadeIn(duration: 350.ms).slideY(begin: -0.15),

                const SizedBox(height: 14),

                _NumbersCard(
                      onTap: () async {
                        await SoundService.playUiTap();
                        if (!context.mounted) return;
                        Navigator.pushNamed(context, '/numbers');
                      },
                    )
                    .animate()
                    .fadeIn(duration: 250.ms)
                    .scale(
                      begin: const Offset(0.96, 0.96),
                      curve: Curves.easeOutBack,
                      duration: 260.ms,
                    ),

                const SizedBox(height: 14),

                // ✅ Grid الحروف
                Expanded(
                  child: GridView.builder(
                    itemCount: letters.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.0,
                        ),
                    itemBuilder: (context, i) {
                      final letter = letters[i];

                      return _LetterPlanetCard(
                            letter: letter,
                            onTap: () async {
                              await SoundService.click();
                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LetterWordsScreen(letter: letter),
                                ),
                              );
                            },
                          )
                          .animate()
                          .fadeIn(duration: 250.ms, delay: (i * 40).ms)
                          .scale(
                            begin: const Offset(0.97, 0.97),
                            curve: Curves.easeOutBack,
                            duration: 300.ms,
                            delay: (i * 40).ms,
                          );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NumbersCard extends StatelessWidget {
  const _NumbersCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF4A8BFF), Color(0xFF6FD1FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              color: Colors.black12,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(50),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withAlpha(90)),
              ),
              child: const Center(
                child: Icon(
                  Icons.looks_one_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Numbers 1–40',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tap to learn and count together!',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _LetterPlanetCard extends StatelessWidget {
  final String letter;
  final VoidCallback onTap;

  const _LetterPlanetCard({required this.letter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // ألوان متنوعة حسب الحرف (بدون ما نحتاج مكتبات)
    final colors = [
      const [Color(0xFF8E7CFF), Color(0xFF60D5FF)],
      const [Color(0xFFFF7AA2), Color(0xFFFFD36A)],
      const [Color(0xFF6FE7B7), Color(0xFF60D5FF)],
      const [Color(0xFFFFB86B), Color(0xFFFF7AA2)],
      const [Color(0xFF60D5FF), Color(0xFF8E7CFF)],
      const [Color(0xFFFFD36A), Color(0xFF6FE7B7)],
    ];
    final idx = (letter.codeUnitAt(0) - 'A'.codeUnitAt(0)) % colors.length;
    final gradientColors = colors[idx];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 14,
              color: Colors.black12,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withAlpha(64),
              border: Border.all(color: Colors.white.withAlpha(89)),
            ),
            child: Center(
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
