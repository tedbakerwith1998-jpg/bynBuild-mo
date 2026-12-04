import 'dart:math';

import 'package:flutter/material.dart';

import '../config.dart';
import '../fx.dart';
import '../questions.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';
import 'duel_screen.dart';
import 'quiz_screen.dart';
import 'records_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _difficulties = ['الكل', 'سهل', 'متوسط', 'صعب'];

  String _category = 'الكل';
  int _difficulty = 0;
  int _mode = 0;
  int _best = 0;
  bool _sound = true;
  bool _loading = true;
  PlayerStats _stats = PlayerStats.empty;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final best = await Store.bestScore();
    final sound = await Store.soundOn();
    final stats = await Store.stats();
    Fx.enabled = sound;
    if (!mounted) return;
    setState(() {
      _best = best;
      _sound = sound;
      _stats = stats;
      _loading = false;
    });
  }

  List<Question> _pick(int count) {
    final pool = kQuestions.where((q) {
      final okCategory = _category == 'الكل' || q.category == _category;
      final okDifficulty = _difficulty == 0 || q.difficulty == _difficulty;
      return okCategory && okDifficulty;
    }).toList();
    pool.shuffle(Random());
    return pool.take(count).toList();
  }

  Future<void> _toggleSound() async {
    final next = !_sound;
    Fx.enabled = next;
    await Store.setSoundOn(next);
    if (!mounted) return;
    setState(() => _sound = next);
  }

  Future<void> _start() async {
    final count = _mode == 0 ? kQuestionsPerRound : kDuelQuestionsPerPlayer * 2;
    final questions = _pick(count);
    if (questions.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الأسئلة في الفلتر ده قليلة، جرّب فئة أو صعوبة تانية')),
      );
      return;
    }
    Fx.tap();
    if (_mode == 0) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            questions: questions,
            categoryLabel: _category,
            difficultyLabel: _difficulties[_difficulty],
          ),
        ),
      );
    } else {
      final names = await _askNames();
      if (names == null || !mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DuelScreen(
            questions: questions,
            nameA: names[0],
            nameB: names[1],
            categoryLabel: _category,
            difficultyLabel: _difficulties[_difficulty],
          ),
        ),
      );
    }
    if (mounted) _load();
  }

  Future<List<String>?> _askNames() async {
    final a = TextEditingController(text: 'لاعب 1');
    final b = TextEditingController(text: 'لاعب 2');
    final result = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('أسماء اللاعبين'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: a,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: 'اللاعب الأول'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: b,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(labelText: 'اللاعب الثاني'),
            ),
            const SizedBox(height: 6),
            const Text(
              'كل واحد بياخد 8 أسئلة، والموبايل بيتسلّم بين الدورين.',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B6785)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final na = a.text.trim();
              final nb = b.text.trim();
              Navigator.of(ctx).pop(<String>[
                na.isEmpty ? 'لاعب 1' : na,
                nb.isEmpty ? 'لاعب 2' : nb,
              ]);
            },
            child: const Text('يلا'),
          ),
        ],
      ),
    );
    a.dispose();
    b.dispose();
    return result;
  }

  Future<void> _openRecords(int tab) async {
    Fx.tap();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecordsScreen(initialTab: tab)),
    );
    if (mounted) _load();
  }

  Widget _pill(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(46),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('أسئلة وأجوبة'),
          actions: [
            IconButton(
              onPressed: _toggleSound,
              tooltip: 'الصوت',
              icon: Icon(_sound ? Icons.volume_up : Icons.volume_off),
            ),
            IconButton(
              onPressed: () => _openRecords(0),
              tooltip: 'النتائج',
              icon: const Icon(Icons.leaderboard),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    decoration: BoxDecoration(
                      gradient: kPrimaryGradient,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: kSeed.withAlpha(70),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'أفضل نتيجة',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        Text(
                          '$_best',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 46,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _pill('${_stats.rounds} جولة'),
                            _pill('${_stats.totalCorrect} إجابة صح'),
                            _pill('${_stats.categories.length} فئة'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SectionLabel('طريقة اللعب'),
                  Row(
                    children: [
                      ChoiceCard(
                        icon: Icons.person,
                        title: 'لاعب واحد',
                        subtitle: '10 أسئلة ونقاط حسب السرعة',
                        selected: _mode == 0,
                        onTap: () => setState(() => _mode = 0),
                      ),
                      const SizedBox(width: 12),
                      ChoiceCard(
                        icon: Icons.groups,
                        title: 'لاعبين',
                        subtitle: 'نفس الموبايل، دور ورا دور',
                        selected: _mode == 1,
                        onTap: () => setState(() => _mode = 1),
                      ),
                    ],
                  ),
                  const SectionLabel('الفئة'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in ['الكل', ...kCategories])
                        ChoiceChip(
                          label: Text(c),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SectionLabel('الصعوبة'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < _difficulties.length; i++)
                        ChoiceChip(
                          label: Text(_difficulties[i]),
                          selected: _difficulty == i,
                          onSelected: (_) => setState(() => _difficulty = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _start,
                      style: FilledButton.styleFrom(
                        backgroundColor: kSeed,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Text(
                        _mode == 0 ? 'ابدأ اللعب' : 'ابدأ التحدي',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => _openRecords(0),
                          icon: const Icon(Icons.emoji_events, size: 18),
                          label: const Text('أفضل النتائج'),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => _openRecords(1),
                          icon: const Icon(Icons.military_tech, size: 18),
                          label: const Text('الإنجازات'),
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: Text(
                      '${kQuestions.length} سؤال في ${kCategories.length} فئة، كلها بدون إنترنت',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8A86A3),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
