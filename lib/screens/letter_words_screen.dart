import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/letters_data.dart';
import '../services/sound_service.dart';
import '../widgets/word_card.dart';

class LetterWordsScreen extends StatelessWidget {
  final String letter;
  const LetterWordsScreen({super.key, required this.letter});

  @override
  Widget build(BuildContext context) {
    final items = wordsByLetter[letter] ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text('Words with $letter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== Letter "planet" button =====
            GestureDetector(
              onTap: () async {
                await SoundService.playLetter(letter);
              },
              child:
                  Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 18,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8E7CFF), Color(0xFF60D5FF)],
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
                        child: Row(
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(64),
                                border: Border.all(
                                  color: Colors.white.withAlpha(89),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tap the letter',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Hear the letter sound 🔊',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(56),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.volume_up_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: -0.15, curve: Curves.easeOut)
                      .shimmer(duration: 1200.ms, delay: 300.ms),
            ),

            const SizedBox(height: 14),

            // ===== Words grid =====
            Expanded(
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, i) {
                  final item = items[i];
                  return WordCard(
                    item: item,
                    onTap: () async {
                      await SoundService.playWord(item.audioFile);
                    },
                  ).animate().scale(
                    begin: const Offset(0.98, 0.98),
                    duration: 220.ms,
                    delay: (i * 60).ms,
                    curve: Curves.easeOutBack,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
