import '../models/word_item.dart';

const letters = ['A', 'B', 'C', 'D'];
//إنشاء map لربط كل حرف بالكلمات التابعة له
const wordsByLetter = <String, List<WordItem>>{
  'A': [
    WordItem(
      word: 'Airplane',
      imagePath: 'assets/images/airplane.jpg',
      audioFile: 'airplane.mp3',
      phrase: 'This is an airplane.',
    ),
    WordItem(
      word: 'Ant',
      imagePath: 'assets/images/ant.jpg',
      audioFile: 'ant.mp3',
      phrase: 'This is an ant.',
    ),
    WordItem(
      word: 'Apple',
      imagePath: 'assets/images/Apple.png',
      audioFile: 'apple.mp3',
      phrase: 'This is an apple.',
    ),
  ],
  'B': [
    WordItem(
      word: 'Ball',
      imagePath: 'assets/images/ball.jpg',
      audioFile: 'ball.mp3',
      phrase: 'This is a ball.',
    ),
    WordItem(
      word: 'Banana',
      imagePath: 'assets/images/banana.jpg',
      audioFile: 'banana.mp3',
      phrase: 'This is a banana.',
    ),
    WordItem(
      word: 'Bear',
      imagePath: 'assets/images/bear.jpg',
      audioFile: 'bear.mp3',
      phrase: 'This is a bear.',
    ),
  ],
  'C': [
    WordItem(
      word: 'Cake',
      imagePath: 'assets/images/cake.png',
      audioFile: 'cake.mp3',
      phrase: 'This is a cake.',
    ),
    WordItem(
      word: 'Car',
      imagePath: 'assets/images/car.png',
      audioFile: 'car.mp3',
      phrase: 'This is a car.',
    ),
    WordItem(
      word: 'Cat',
      imagePath: 'assets/images/cat.jpg',
      audioFile: 'cat.mp3',
      phrase: 'This is a cat.',
    ),
  ],
  'D': [
    WordItem(
      word: 'Dog',
      imagePath: 'assets/images/dog.webp',
      audioFile: 'dog.mp3',
      phrase: 'This is a dog.',
    ),
    WordItem(
      word: 'Drum',
      imagePath: 'assets/images/drum.jpg',
      audioFile: 'drum.mp3',
      phrase: 'This is a drum.',
    ),
    WordItem(
      word: 'Duck',
      imagePath: 'assets/images/duck.webp',
      audioFile: 'duck.mp3',
      phrase: 'This is a duck.',
    ),
  ],
};
