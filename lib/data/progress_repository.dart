import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/progress_models.dart';

class ProgressRepository {
  static const _ageKey = 'child_age_group';
  static const _progressKey = 'planet_progress';

  Future<AgeGroup?> loadAgeGroup() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ageKey);
    return AgeGroup.fromStorage(raw);
  }

  Future<void> saveAgeGroup(AgeGroup group) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ageKey, group.storageValue);
  }

  Future<PlanetProgress> loadProgress(String planetId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_progressKey);
    if (raw == null) return const PlanetProgress();
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      final planetData = decoded[planetId];
      return PlanetProgress.fromMap(
        (planetData as Map?)?.cast<String, dynamic>(),
      );
    }
    return const PlanetProgress();
  }

  Future<void> saveProgress(String planetId, PlanetProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_progressKey);
    final decoded = raw != null ? jsonDecode(raw) : <String, dynamic>{};
    final data = (decoded is Map<String, dynamic>)
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{};
    data[planetId] = progress.toMap();
    await prefs.setString(_progressKey, jsonEncode(data));
  }

  Future<void> addSticker(String planetId, String stickerId) async {
    final current = await loadProgress(planetId);
    if (current.stickers.contains(stickerId)) return;
    final updated = current.copyWith(
      stickers: [...current.stickers, stickerId],
    );
    await saveProgress(planetId, updated);
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ageKey);
    await prefs.remove(_progressKey);
  }
}
