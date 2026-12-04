import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'achievements.dart';

class ScoreEntry {
  final int score;
  final int correct;
  final int total;
  final String category;
  final String difficulty;
  final String mode;
  final DateTime date;

  const ScoreEntry({
    required this.score,
    required this.correct,
    required this.total,
    required this.category,
    required this.difficulty,
    required this.mode,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        's': score,
        'c': correct,
        't': total,
        'cat': category,
        'dif': difficulty,
        'm': mode,
        'd': date.toIso8601String(),
      };

  static ScoreEntry fromJson(Map<String, dynamic> j) {
    return ScoreEntry(
      score: (j['s'] as num?)?.toInt() ?? 0,
      correct: (j['c'] as num?)?.toInt() ?? 0,
      total: (j['t'] as num?)?.toInt() ?? 0,
      category: (j['cat'] as String?) ?? '',
      difficulty: (j['dif'] as String?) ?? '',
      mode: (j['m'] as String?) ?? '',
      date: DateTime.tryParse((j['d'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}

class RoundResult {
  final int score;
  final int correct;
  final int total;
  final String category;
  final String difficulty;
  final String mode;
  final int bestStreak;
  final bool usedLifeline;
  final bool duel;
  final bool duelWon;

  const RoundResult({
    required this.score,
    required this.correct,
    required this.total,
    required this.category,
    required this.difficulty,
    required this.mode,
    required this.bestStreak,
    required this.usedLifeline,
    this.duel = false,
    this.duelWon = false,
  });
}

class PlayerStats {
  final int rounds;
  final int duels;
  final int duelsWon;
  final int totalCorrect;
  final int totalAnswered;
  final int bestScore;
  final int bestStreak;
  final int perfectRounds;
  final int noHelpRounds;
  final Set<String> categories;

  const PlayerStats({
    required this.rounds,
    required this.duels,
    required this.duelsWon,
    required this.totalCorrect,
    required this.totalAnswered,
    required this.bestScore,
    required this.bestStreak,
    required this.perfectRounds,
    required this.noHelpRounds,
    required this.categories,
  });

  static const PlayerStats empty = PlayerStats(
    rounds: 0,
    duels: 0,
    duelsWon: 0,
    totalCorrect: 0,
    totalAnswered: 0,
    bestScore: 0,
    bestStreak: 0,
    perfectRounds: 0,
    noHelpRounds: 0,
    categories: <String>{},
  );
}

class SaveOutcome {
  final bool newBest;
  final int best;
  final List<Achievement> unlocked;

  const SaveOutcome({
    required this.newBest,
    required this.best,
    required this.unlocked,
  });
}

class Store {
  Store._();

  static const String _kBest = 'best_score';
  static const String _kScores = 'scores_v2';
  static const String _kUnlocked = 'ach_v2';
  static const String _kRounds = 'st_rounds';
  static const String _kDuels = 'st_duels';
  static const String _kDuelsWon = 'st_duels_won';
  static const String _kCorrect = 'st_correct';
  static const String _kAnswered = 'st_answered';
  static const String _kStreak = 'st_streak';
  static const String _kPerfect = 'st_perfect';
  static const String _kNoHelp = 'st_nohelp';
  static const String _kCats = 'st_cats';
  static const String _kSound = 'fx_on';

  static Future<SharedPreferences> _p() => SharedPreferences.getInstance();

  static Future<int> bestScore() async {
    final prefs = await _p();
    return prefs.getInt(_kBest) ?? 0;
  }

  static Future<bool> soundOn() async {
    final prefs = await _p();
    return prefs.getBool(_kSound) ?? true;
  }

  static Future<void> setSoundOn(bool on) async {
    final prefs = await _p();
    await prefs.setBool(_kSound, on);
  }

  static Future<List<ScoreEntry>> leaderboard() async {
    final prefs = await _p();
    final raw = prefs.getStringList(_kScores) ?? <String>[];
    final list = <ScoreEntry>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          list.add(ScoreEntry.fromJson(decoded));
        }
      } catch (_) {
        // تجاهل أي سجل تالف بدل أن تتعطل الشاشة
      }
    }
    list.sort((a, b) => b.score.compareTo(a.score));
    return list;
  }

  static Future<PlayerStats> stats() async {
    final prefs = await _p();
    return PlayerStats(
      rounds: prefs.getInt(_kRounds) ?? 0,
      duels: prefs.getInt(_kDuels) ?? 0,
      duelsWon: prefs.getInt(_kDuelsWon) ?? 0,
      totalCorrect: prefs.getInt(_kCorrect) ?? 0,
      totalAnswered: prefs.getInt(_kAnswered) ?? 0,
      bestScore: prefs.getInt(_kBest) ?? 0,
      bestStreak: prefs.getInt(_kStreak) ?? 0,
      perfectRounds: prefs.getInt(_kPerfect) ?? 0,
      noHelpRounds: prefs.getInt(_kNoHelp) ?? 0,
      categories: (prefs.getStringList(_kCats) ?? <String>[]).toSet(),
    );
  }

  static Future<Set<String>> unlockedIds() async {
    final prefs = await _p();
    return (prefs.getStringList(_kUnlocked) ?? <String>[]).toSet();
  }

  static Future<SaveOutcome> saveRound(RoundResult r) async {
    final prefs = await _p();

    final oldBest = prefs.getInt(_kBest) ?? 0;
    final newBest = r.score > oldBest;
    final best = newBest ? r.score : oldBest;
    if (newBest) {
      await prefs.setInt(_kBest, r.score);
    }

    final entry = ScoreEntry(
      score: r.score,
      correct: r.correct,
      total: r.total,
      category: r.category,
      difficulty: r.difficulty,
      mode: r.mode,
      date: DateTime.now(),
    );
    final saved = await leaderboard();
    saved.add(entry);
    saved.sort((a, b) => b.score.compareTo(a.score));
    final trimmed = saved.take(15).toList();
    await prefs.setStringList(
      _kScores,
      trimmed.map((e) => jsonEncode(e.toJson())).toList(),
    );

    final rounds = (prefs.getInt(_kRounds) ?? 0) + 1;
    await prefs.setInt(_kRounds, rounds);

    final totalCorrect = (prefs.getInt(_kCorrect) ?? 0) + r.correct;
    await prefs.setInt(_kCorrect, totalCorrect);
    final totalAnswered = (prefs.getInt(_kAnswered) ?? 0) + r.total;
    await prefs.setInt(_kAnswered, totalAnswered);

    final oldStreak = prefs.getInt(_kStreak) ?? 0;
    if (r.bestStreak > oldStreak) {
      await prefs.setInt(_kStreak, r.bestStreak);
    }

    var perfect = prefs.getInt(_kPerfect) ?? 0;
    if (r.total > 0 && r.correct == r.total) {
      perfect += 1;
      await prefs.setInt(_kPerfect, perfect);
    }

    if (!r.usedLifeline && r.correct >= 8) {
      await prefs.setInt(_kNoHelp, (prefs.getInt(_kNoHelp) ?? 0) + 1);
    }

    if (r.duel) {
      await prefs.setInt(_kDuels, (prefs.getInt(_kDuels) ?? 0) + 1);
      if (r.duelWon) {
        await prefs.setInt(_kDuelsWon, (prefs.getInt(_kDuelsWon) ?? 0) + 1);
      }
    }

    final cats = (prefs.getStringList(_kCats) ?? <String>[]).toSet();
    if (r.category.isNotEmpty && r.category != 'الكل' && r.category != 'كل الفئات') {
      cats.add(r.category);
      await prefs.setStringList(_kCats, cats.toList());
    }

    final unlocked = await unlockedIds();
    final fresh = <Achievement>[];
    for (final a in kAchievements) {
      if (unlocked.contains(a.id)) continue;
      if (_earned(a.id, rounds, totalCorrect, cats.length, r)) {
        fresh.add(a);
      }
    }
    if (fresh.isNotEmpty) {
      final ids = unlocked.toList();
      for (final a in fresh) {
        ids.add(a.id);
      }
      await prefs.setStringList(_kUnlocked, ids);
    }

    return SaveOutcome(newBest: newBest, best: best, unlocked: fresh);
  }

  static bool _earned(
      String id, int rounds, int totalCorrect, int catCount, RoundResult r) {
    switch (id) {
      case 'first':
        return rounds >= 1;
      case 'score100':
        return r.score >= 100;
      case 'score250':
        return r.score >= 250;
      case 'perfect':
        return r.total > 0 && r.correct == r.total;
      case 'streak5':
        return r.bestStreak >= 5;
      case 'nohelp':
        return !r.usedLifeline && r.correct >= 8;
      case 'duel':
        return r.duel;
      case 'duelwin':
        return r.duel && r.duelWon;
      case 'c50':
        return totalCorrect >= 50;
      case 'cats8':
        return catCount >= 8;
      case 'rounds10':
        return rounds >= 10;
      default:
        return false;
    }
  }
}
