import 'package:flutter/material.dart';

class LetterCard extends StatelessWidget {
  final String letter;
  final VoidCallback onTap;

  const LetterCard({super.key, required this.letter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black12,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter,
            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}
