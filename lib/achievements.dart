import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  const Achievement(this.id, this.title, this.description, this.icon);
}

const List<Achievement> kAchievements = [
  Achievement('first', 'أول خطوة', 'العب أول جولة كاملة', Icons.flag),
  Achievement('score100', 'مئة نقطة', 'اجمع 100 نقطة في جولة واحدة', Icons.star),
  Achievement('score250', 'مئتان وخمسون', 'اجمع 250 نقطة في جولة واحدة', Icons.bolt),
  Achievement('perfect', 'علامة كاملة', 'أجب صح على كل أسئلة الجولة', Icons.workspace_premium),
  Achievement('streak5', 'خمسة على التوالي', 'أجب صح على 5 أسئلة متتالية', Icons.local_fire_department),
  Achievement('nohelp', 'على قوتك', 'جولة بـ 8 إجابات صح بدون أي وسيلة مساعدة', Icons.school),
  Achievement('duel', 'أول تحدي', 'العب وضع اللاعبين على نفس الموبايل', Icons.groups),
  Achievement('duelwin', 'الفائز', 'اكسب جولة تحدي بين لاعبين', Icons.emoji_events),
  Achievement('c50', 'خمسون صح', 'اجمع 50 إجابة صحيحة في كل الجولات', Icons.verified),
  Achievement('cats8', 'جولة في الفئات', 'العب في 8 فئات مختلفة', Icons.grid_view),
  Achievement('rounds10', 'محترف', 'العب 10 جولات', Icons.military_tech),
];

Achievement? achievementById(String id) {
  for (final a in kAchievements) {
    if (a.id == id) return a;
  }
  return null;
}
