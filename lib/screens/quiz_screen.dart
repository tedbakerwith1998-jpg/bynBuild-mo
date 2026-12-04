import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../config.dart';
import '../fx.dart';
import '../questions.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String categoryLabel;
  final String difficultyLabel;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.categoryLabel,
    required this.difficultyLabel,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int _correct = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _seconds = kSecondsPerQuestion;
  int _totalSeconds = kSecondsPerQuestion;
  int? _selected;
  bool _answered = false;
  bool _fiftyUsed = false;
  bool _extraUsed = false;
  bool _saving = false;
  Set<int> _removed = <int>{};
  Timer? _timer;

  Question get _q => widget.questions[_index];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_answered) return;
      setState(() {
        _seconds -= 1;
        if (_seconds < 0) _seconds = 0;
      });
      if (_seconds <= 0) {
        _answer(null);
      }
    });
  }

  void _answer(int? choice) {
    if (_answered) return;
    _timer?.cancel();
    final ok = choice == _q.correctIndex;
    if (ok) {
      Fx.correct();
    } else {
      Fx.wrong();
    }
    setState(() {
      _answered = true;
      _selected = choice;
      if (ok) {
        _correct += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
        _score += 10 * _q.difficulty + _seconds;
      } else {
        _streak = 0;
      }
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _next();
    });
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= widget.questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index += 1;
      _answered = false;
      _selected = null;
      _removed = <int>{};
      _seconds = kSecondsPerQuestion;
      _totalSeconds = kSecondsPerQuestion;
    });
    _startTimer();
  }

  Future<void> _finish() async {
    if (_saving) return;
    _saving = true;
    _timer?.cancel();
    final outcome = await Store.saveRound(
      RoundResult(
        score: _score,
        correct: _correct,
        total: widget.questions.length,
        category: widget.categoryLabel,
        difficulty: widget.difficultyLabel,
        mode: 'لاعب واحد',
        bestStreak: _bestStreak,
        usedLifeline: _fiftyUsed || _extraUsed,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: _score,
          correct: _correct,
          total: widget.questions.length,
          bestStreak: _bestStreak,
          newBest: outcome.newBest,
          best: outcome.best,
          unlocked: outcome.unlocked,
        ),
      ),
    );
  }

  void _useFifty() {
    if (_fiftyUsed || _answered) return;
    final wrong = <int>[];
    for (var i = 0; i < _q.options.length; i++) {
      if (i != _q.correctIndex) wrong.add(i);
    }
    wrong.shuffle(Random());
    final remove = wrong.take(2).toSet();
    Fx.lifeline();
    setState(() {
      _fiftyUsed = true;
      _removed = remove;
    });
  }

  void _useExtra() {
    if (_extraUsed || _answered) return;
    Fx.lifeline();
    setState(() {
      _extraUsed = true;
      _seconds += kExtraSeconds;
      _totalSeconds += kExtraSeconds;
    });
  }

  Color _tileColor(int i) {
    if (_answered) {
      if (i == _q.correctIndex) return const Color(0xFFDCF5E5);
      if (i == _selected) return const Color(0xFFFFE2E2);
      return Colors.white;
    }
    if (_removed.contains(i)) return const Color(0xFFF1EFF8);
    return Colors.white;
  }

  Color _tileBorder(int i) {
    if (_answered) {
      if (i == _q.correctIndex) return const Color(0xFF35A46B);
      if (i == _selected) return const Color(0xFFE04B4B);
      return const Color(0xFFE2DEF7);
    }
    if (_removed.contains(i)) return const Color(0xFFE2DEF7);
    return const Color(0xFFE2DEF7);
  }

  IconData? _tileIcon(int i) {
    if (!_answered) return null;
    if (i == _q.correctIndex) return Icons.check_circle;
    if (i == _selected) return Icons.cancel;
    return null;
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('تخرج من الجولة؟'),
        content: const Text('النتيجة الحالية مش هتتحفظ.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('أكمل'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.questions.length;
    final timeRatio = _totalSeconds == 0 ? 0.0 : _seconds / _totalSeconds;
    final lowTime = _seconds <= 5 && !_answered;

    return PopScope(
      canPop: false,
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: IconButton(
              onPressed: _confirmExit,
              icon: const Icon(Icons.close),
            ),
            title: Text('سؤال ${_index + 1} من $total'),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      '$_score',
                      key: ValueKey<int>(_score),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: (_index + 1) / total,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE7E3F8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: lowTime
                            ? const Color(0xFFFFE2E2)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: lowTime
                              ? const Color(0xFFE04B4B)
                              : const Color(0xFFE2DEF7),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.timer,
                            size: 16,
                            color: lowTime
                                ? const Color(0xFFE04B4B)
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_seconds',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: lowTime
                                  ? const Color(0xFFE04B4B)
                                  : kInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: timeRatio,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFE7E3F8),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      lowTime
                          ? const Color(0xFFE04B4B)
                          : const Color(0xFF6C4CE0),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.06, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            key: ValueKey<int>(_index),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFE2DEF7),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0F000000),
                                  blurRadius: 14,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EDFF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _q.category,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF5B4BE0),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _q.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    height: 1.5,
                                    fontWeight: FontWeight.w700,
                                    color: kInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            LifelineButton(
                              icon: Icons.filter_alt_off,
                              label: 'شيل إجابتين',
                              used: _fiftyUsed,
                              enabled: !_answered,
                              onTap: _useFifty,
                            ),
                            const SizedBox(width: 10),
                            LifelineButton(
                              icon: Icons.more_time,
                              label: '+10 ثانية',
                              used: _extraUsed,
                              enabled: !_answered,
                              onTap: _useExtra,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < _q.options.length; i++)
                          if (!_removed.contains(i) || _answered)
                            AnswerTile(
                              text: _q.options[i],
                              color: _tileColor(i),
                              border: _tileBorder(i),
                              icon: _tileIcon(i),
                              enabled: !_answered && !_removed.contains(i),
                              onTap: () => _answer(i),
                            ),
                      ],
                    ),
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
