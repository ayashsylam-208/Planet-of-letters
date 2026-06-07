class WordItem {
  final String word;
  final String imagePath;
  final String audioFile; // مثل apple.mp3
  final String? phrase; // optional sentence like "This is an apple."

  const WordItem({
    required this.word,
    required this.imagePath,
    required this.audioFile,
    this.phrase,
  });
}
