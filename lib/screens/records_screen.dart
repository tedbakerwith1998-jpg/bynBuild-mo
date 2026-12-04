import 'package:flutter/material.dart';

import '../achievements.dart';
import '../storage.dart';
import '../theme.dart';
import '../widgets.dart';

class RecordsScreen extends StatefulWidget {
  final int initialTab;

  const RecordsScreen({super.key, this.initialTab = 0});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  List<ScoreEntry> _scores = <ScoreEntry>[];
  Set<String> _unlocked = <String>{};
  PlayerStats _stats = PlayerStats.empty;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final scores = await Store.leaderboard();
    final unlocked = await Store.unlockedIds();
    final stats = await Store.stats();
    if (!mounted) return;
    setState(() {
      _scores = scores;
      _unlocked = unlocked;
      _stats = stats;
      _loading = false;
    });
  }

  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('النتائج والإنجازات'),
            bottom: const TabBar(
              indicatorColor: kSeed,
              labelColor: kInk,
              unselectedLabelColor: Color(0xFF8A86A3),
              labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              tabs: [
                Tab(text: 'أفضل النتائج'),
                Tab(text: 'الإنجازات'),
              ],
            ),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  children: [
                    _scoresTab(),
                    _achievementsTab(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _scoresTab() {
    if (_scores.isEmpty) {
      return const _Empty(
        icon: Icons.emoji_events_outlined,
        title: 'لسه مفيش نتائج',
        body: 'العب أول جولة وهتلاقي أفضل 15 نتيجة هنا.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Row(
          children: [
            StatTile(
              label: 'أفضل نتيجة',
              value: '${_stats.bestScore}',
              icon: Icons.emoji_events,
            ),
            const SizedBox(width: 10),
            StatTile(
              label: 'جولات',
              value: '${_stats.rounds}',
              icon: Icons.casino,
            ),
            const SizedBox(width: 10),
            StatTile(
              label: 'إجابات صح',
              value: '${_stats.totalCorrect}',
              icon: Icons.check_circle,
            ),
          ],
        ),
        const SectionLabel('أفضل 15 نتيجة'),
        for (var i = 0; i < _scores.length; i++)
          _ScoreRow(
            rank: i + 1,
            entry: _scores[i],
            date: _date(_scores[i].date),
          ),
      ],
    );
  }

  Widget _achievementsTab() {
    final unlockedCount = _unlocked.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: kPrimaryGradient,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$unlockedCount من ${kAchievements.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'إنجازات مفتوحة',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: kAchievements.isEmpty
                      ? 0
                      : unlockedCount / kAchievements.length,
                  minHeight: 8,
                  backgroundColor: Colors.white.withAlpha(60),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SectionLabel('كل الإنجازات'),
        for (final a in kAchievements)
          _AchievementRow(
            achievement: a,
            unlocked: _unlocked.contains(a.id),
          ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final int rank;
  final ScoreEntry entry;
  final String date;

  const _ScoreRow({
    required this.rank,
    required this.entry,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final top = rank <= 3;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: top ? const Color(0xFFF5C46B) : const Color(0xFFE2DEF7),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: top ? kGoldGradient : null,
              color: top ? null : const Color(0xFFF1EDFF),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: top ? Colors.white : kSeed,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.score} نقطة',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.category} · ${entry.difficulty} · ${entry.correct}/${entry.total} صح',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B6785),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.mode,
                style: const TextStyle(fontSize: 11, color: Color(0xFF8A86A3)),
              ),
              const SizedBox(height: 2),
              Text(
                date,
                style: const TextStyle(fontSize: 10, color: Color(0xFFB0ACC4)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  final Achievement achievement;
  final bool unlocked;

  const _AchievementRow({required this.achievement, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked ? Colors.white : const Color(0xFFF3F1FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked ? const Color(0xFFF5C46B) : const Color(0xFFE2DEF7),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: unlocked ? kGoldGradient : null,
              color: unlocked ? null : const Color(0xFFE7E3F8),
              shape: BoxShape.circle,
            ),
            child: Icon(
              unlocked ? achievement.icon : Icons.lock_outline,
              size: 22,
              color: unlocked ? Colors.white : const Color(0xFF9C97B8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: unlocked ? kInk : const Color(0xFF8A86A3),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B6785),
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(Icons.verified, size: 20, color: Color(0xFF35A46B)),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _Empty({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: const Color(0xFFB0ACC4)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B6785)),
            ),
          ],
        ),
      ),
    );
  }
}
