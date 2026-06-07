import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../domain/models/content_models.dart';

class ContentRepository {
  ContentRepository({this.basePath = 'assets/content/'});

  final String basePath;

  String _resolve(String relativePath) {
    if (relativePath.startsWith('assets/')) return relativePath;
    return '$basePath$relativePath';
  }

  Future<List<Category>> loadCategories() async {
    final data = await _loadJson(_resolve('categories.json'));
    final list = (data['categories'] as List?) ?? const [];
    return list
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LessonPlan>> loadLessons(String lessonsFile) async {
    final data = await _loadJson(_resolve(lessonsFile));
    final list = (data['lessons'] as List?) ?? const [];
    return list
        .map((e) => LessonPlan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<LearningCard>> loadItems(String itemsFile) async {
    final data = await _loadJson(_resolve(itemsFile));
    final list = (data['items'] as List?) ?? const [];
    return list
        .map((e) => LearningCard.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<QuizQuestion>> loadQuiz(String quizFile) async {
    final data = await _loadJson(_resolve(quizFile));
    final list = (data['questions'] as List?) ?? const [];
    return list
        .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _loadJson(String path) async {
    final raw = await rootBundle.loadString(path);
    final decoded = json.decode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return {};
  }
}
