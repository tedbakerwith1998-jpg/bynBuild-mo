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

class DuelScreen extends StatefulWidget {
  final List<Question> questions;
  final String nameA;
  final String nameB;
  final String categoryLabel;
  final String difficultyLabel;

  const DuelScreen({
    super.key,
    required this.questions,
    required this.nameA,
    required this.nameB,
    required this.categoryLabel,
    required this.difficultyLabel,
  });

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> {
  int _turn = 0;
  bool _handoff = true;
  bool _answered = false;
  bool _saving = false;
  int? _selected;
  int _seconds = kSecondsPerQuestion;
  int _totalSeconds = kSecondsPerQuestion;
  Set<int> _removed = <int>{};
  Timer? _timer;

  final List<int> _score = <int>[0, 0];
  final List<int> _correct = <int>[0, 0];
  final List<int> _streak = <int>[0, 0];
  final List<int> _bestStreak = <int>[0, 0];
  final List<bool> _fiftyUsed = <bool>[false, false];
  final List<bool> _extraUsed = <bool>[false, false];

  Question get _q => widget.questions[_turn];
  int get _player => _turn.isEven ? 0 : 1;
  String get _playerName => _player == 0 ? widget.nameA : widget.nameB;
  int get _perPlayer => widget.questions.length ~/ 2;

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

  void _begin() {
    Fx.tap();
    setState(() {
      _handoff = false;
      _answered = false;
      _selected = null;
      _removed = <int>{};
      _seconds = kSecondsPerQuestion;
      _totalSeconds = kSecondsPerQuestion;
    });
    _startTimer();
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
        _correct[_player] += 1;
        _streak[_player] += 1;
        if (_streak[_player] > _bestStreak[_player]) {
          _bestStreak[_player] = _streak[_player];
        }
        _score[_player] += 10 * _q.difficulty + _seconds;
      } else {
        _streak[_player] = 0;
      }
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _next();
    });
  }

  void _next() {
    if (!mounted) return;
    if (_turn + 1 >= widget.questions.length) {
      _finish();
      return;
    }
    setState(() {
      _turn += 1;
      _handoff = true;
      _answered = false;
      _selected = null;
      _removed = <int>{};
      _seconds = kSecondsPerQuestion;
      _totalSeconds = kSecondsPerQuestion;
    });
  }

  Future<void> _finish() async {
    if (_saving) return;
    _saving = true;
    _timer?.cancel();
    final scoreA = _score[0];
    final scoreB = _score[1];
    final drawn = scoreA == scoreB;
    final winner = scoreA > scoreB ? 0 : 1;
    final topScore = scoreA > scoreB ? scoreA : scoreB;

    final outcome = await Store.saveRound(
      RoundResult(
        score: topScore,
        correct: _correct[winner],
        total: _perPlayer,
        category: widget.categoryLabel,
        difficulty: widget.difficultyLabel,
        mode: 'لاعبين',
        bestStreak: max(_bestStreak[0], _bestStreak[1]),
        usedLifeline: _fiftyUsed[0] || _fiftyUsed[1] || _extraUsed[0] || _extraUsed[1],
        duel: true,
        duelWon: !drawn,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: topScore,
          correct: _correct[winner],
          total: _perPlayer,
          bestStreak: max(_bestStreak[0], _bestStreak[1]),
          newBest: outcome.newBest,
          best: outcome.best,
          unlocked: outcome.unlocked,
          duelNameA: widget.nameA,
          duelScoreA: scoreA,
          duelNameB: widget.nameB,
          duelScoreB: scoreB,
          drawn: drawn,
        ),
      ),
    );
  }

  void _useFifty() {
    if (_fiftyUsed[_player] || _answered) return;
    final wrong = <int>[];
    for (var i = 0; i < _q.options.length; i++) {
      if (i != _q.correctIndex) wrong.add(i);
    }
    wrong.shuffle(Random());
    Fx.lifeline();
    setState(() {
      _fiftyUsed[_player] = true;
      _removed = wrong.take(2).toSet();
    });
  }

  void _useExtra() {
    if (_extraUsed[_player] || _answered) return;
    Fx.lifeline();
    setState(() {
      _extraUsed[_player] = true;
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

  IconData? _tileIcon(int i) {
    if (!_answered) return null;
    if (i == _q.correctIndex) return Icons.check_circle;
    if (i == _selected) return Icons.cancel;
    return null;
  }

  Widget _handoffView() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: kPrimaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.phone_iphone, color: Colors.white, size: 44),
          ),
          const SizedBox(height: 20),
          Text(
            'دور $_playerName',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'سلّم الموبايل لـ$_playerName وخلي التاني ميشوفش الشاشة',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B6785)),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _miniScore(widget.nameA, _score[0], _player == 0),
              const SizedBox(width: 10),
              _miniScore(widget.nameB, _score[1], _player == 1),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _begin,
              style: FilledButton.styleFrom(
                backgroundColor: kSeed,
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: const Text(
                'أنا جاهز',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniScore(String name, int score, bool active) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF1EDFF) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? kSeed : const Color(0xFFE2DEF7),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B6785)),
            ),
            const SizedBox(height: 4),
            Text(
              '$score',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowTime = _seconds <= 5 && !_answered;

    return PopScope(
      canPop: false,
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              _handoff
                  ? 'تحدي اللاعبين'
                  : '$_playerName · سؤال ${(_turn ~/ 2) + 1} من $_perPlayer',
            ),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '${_score[0]} - ${_score[1]}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: _handoff
              ? _handoffView()
              : Padding(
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
                                value: _totalSeconds == 0
                                    ? 0
                                    : _seconds / _totalSeconds,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFE7E3F8),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  lowTime
                                      ? const Color(0xFFE04B4B)
                                      : const Color(0xFF6C4CE0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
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
                            child: Text(
                              '$_seconds',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color:
                                    lowTime ? const Color(0xFFE04B4B) : kInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                child: Container(
                                  key: ValueKey<int>(_turn),
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFE2DEF7),
                                      width: 1.5,
                                    ),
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
                                          borderRadius:
                                              BorderRadius.circular(20),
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
                                    used: _fiftyUsed[_player],
                                    enabled: !_answered,
                                    onTap: _useFifty,
                                  ),
                                  const SizedBox(width: 10),
                                  LifelineButton(
                                    icon: Icons.more_time,
                                    label: '+10 ثانية',
                                    used: _extraUsed[_player],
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
                                    border: const Color(0xFFE2DEF7),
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
