import 'dart:math';

import 'package:flutter/material.dart';

import '../achievements.dart';
import '../theme.dart';
import '../widgets.dart';
import 'records_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int correct;
  final int total;
  final int bestStreak;
  final int best;
  final bool newBest;
  final List<Achievement> unlocked;
  final String? duelNameA;
  final String? duelNameB;
  final int? duelScoreA;
  final int? duelScoreB;
  final bool drawn;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correct,
    required this.total,
    required this.bestStreak,
    required this.newBest,
    required this.best,
    required this.unlocked,
    this.duelNameA,
    this.duelNameB,
    this.duelScoreA,
    this.duelScoreB,
    this.drawn = false,
  });

  bool get _isDuel => duelNameA != null && duelNameB != null;

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(_isDuel ? 'نتيجة التحدي' : 'النتيجة'),
        ),
        body: Stack(
          children: [
            if (newBest || (_isDuel && !drawn)) const _Confetti(),
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      gradient: newBest ? kGoldGradient : kPrimaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (newBest ? const Color(0xFFF06C3C) : kSeed)
                              .withAlpha(70),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: score.toDouble()),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Text(
                              value.round().toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 54,
                                fontWeight: FontWeight.w900,
                                height: 1,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'نقطة',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (_isDuel)
                  _duelBanner()
                else if (newBest)
                  _banner(
                    'رقم قياسي جديد!',
                    'أفضل نتيجة قبل كده كانت $best',
                    Icons.emoji_events,
                  )
                else
                  _banner(
                    'جولة خلصت',
                    'أفضل نتيجة عندك: $best نقطة',
                    Icons.flag,
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    StatTile(
                      label: 'إجابات صح',
                      value: '$correct/$total',
                      icon: Icons.check_circle_outline,
                    ),
                    const SizedBox(width: 10),
                    StatTile(
                      label: 'أطول سلسلة',
                      value: '$bestStreak',
                      icon: Icons.local_fire_department,
                    ),
                    const SizedBox(width: 10),
                    StatTile(
                      label: 'أفضل نتيجة',
                      value: '${newBest ? score : best}',
                      icon: Icons.workspace_premium,
                    ),
                  ],
                ),
                if (unlocked.isNotEmpty) ...[
                  const SectionLabel('إنجازات جديدة'),
                  for (final a in unlocked)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: kGoldGradient,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Icon(a.icon, color: Colors.white, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  a.description,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: kSeed,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                    ),
                    child: const Text(
                      'تمام',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RecordsScreen(initialTab: 0),
                      ),
                    );
                  },
                  icon: const Icon(Icons.leaderboard, size: 18),
                  label: const Text('شوف الترتيب والإنجازات'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _duelBanner() {
    final a = duelNameA ?? '';
    final b = duelNameB ?? '';
    final sa = duelScoreA ?? 0;
    final sb = duelScoreB ?? 0;
    final title = drawn ? 'تعادل!' : 'كسب $a';
    final sub = drawn ? 'الاتنين $sa نقطة' : '$a $sa · $b $sb';
    return _banner(title, sub, drawn ? Icons.handshake : Icons.emoji_events);
  }

  Widget _banner(String title, String sub, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2DEF7), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: kSeed, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B6785),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Confetti extends StatefulWidget {
  const _Confetti();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    const colors = [
      Color(0xFF6C4CE0),
      Color(0xFF3F8DF5),
      Color(0xFFFFB443),
      Color(0xFFF06C3C),
      Color(0xFF35A46B),
    ];
    _pieces = List<_Piece>.generate(26, (i) {
      return _Piece(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        speed: 0.5 + rnd.nextDouble(),
        spin: (rnd.nextDouble() - 0.5) * 3,
        color: colors[i % colors.length],
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox.expand(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _ConfettiPainter(_controller.value, _pieces),
            );
          },
        ),
      ),
    );
  }
}

class _Piece {
  final double x;
  final double y;
  final double speed;
  final double spin;
  final Color color;

  const _Piece({
    required this.x,
    required this.y,
    required this.speed,
    required this.spin,
    required this.color,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_Piece> pieces;

  _ConfettiPainter(this.progress, this.pieces);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final dy = (p.y + progress * p.speed) % 1.0;
      paint.color = p.color.withAlpha(180);
      canvas.save();
      canvas.translate(p.x * size.width, dy * size.height);
      canvas.rotate(progress * p.spin * 6.28);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 7, height: 11),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
