import 'package:flutter/material.dart';

class LevelGoal {
  final LevelGoalType type;
  final int target;

  const LevelGoal(this.type, this.target);

  String labelEn() {
    switch (type) {
      case LevelGoalType.stars: return '$target stars';
      case LevelGoalType.gems: return '$target gems';
      case LevelGoalType.diamonds: return '$target diamonds';
      case LevelGoalType.lines: return '$target lines';
      case LevelGoalType.score: return '$target points';
    }
  }

  String labelAr() {
    switch (type) {
      case LevelGoalType.stars: return '$target نجمة';
      case LevelGoalType.gems: return '$target جوهرة';
      case LevelGoalType.diamonds: return '$target ماسة';
      case LevelGoalType.lines: return 'مسح $target سطر';
      case LevelGoalType.score: return '$target نقطة';
    }
  }

  IconData icon() {
    switch (type) {
      case LevelGoalType.stars: return Icons.star_rounded;
      case LevelGoalType.gems: return Icons.diamond_rounded;
      case LevelGoalType.diamonds: return Icons.auto_awesome_rounded;
      case LevelGoalType.lines: return Icons.grid_view_rounded;
      case LevelGoalType.score: return Icons.bolt_rounded;
    }
  }

  Color color() {
    switch (type) {
      case LevelGoalType.stars: return const Color(0xFFFFD700);
      case LevelGoalType.gems: return const Color(0xFF00E5FF);
      case LevelGoalType.diamonds: return const Color(0xFFD500F9);
      case LevelGoalType.lines: return const Color(0xFF00C853);
      case LevelGoalType.score: return const Color(0xFFFF1744);
    }
  }
}

enum LevelGoalType { stars, gems, diamonds, lines, score }

class Level {
  final int number;
  final List<LevelGoal> goals;
  final int rewardCoins;
  final int? movesLimit;
  final String storyEn;
  final String storyAr;
  final String villageBuildEn;
  final String villageBuildAr;

  const Level({
    required this.number,
    required this.goals,
    required this.rewardCoins,
    this.movesLimit,
    required this.storyEn,
    required this.storyAr,
    required this.villageBuildEn,
    required this.villageBuildAr,
  });
}

class Levels {
  static const List<Level> all = [
    Level(
      number: 1,
      goals: [LevelGoal(LevelGoalType.stars, 5)],
      rewardCoins: 30,
      storyEn: "Welcome to my village! It got destroyed... can you help rebuild it?",
      storyAr: "أهلاً بك في قريتي! اتدمرت... ممكن تساعدني أبنيها؟",
      villageBuildEn: "Lucy lays the first stone of her cottage.",
      villageBuildAr: "لوسي تضع أول حجر في كوخها.",
    ),
    Level(
      number: 2,
      goals: [LevelGoal(LevelGoalType.stars, 8), LevelGoal(LevelGoalType.lines, 5)],
      rewardCoins: 40,
      storyEn: "Great start! Now we need more stars to power the village lamps.",
      storyAr: "بداية رائعة! محتاجين نجوم أكتر عشان نضوي القرية.",
      villageBuildEn: "The cottage gets its roof.",
      villageBuildAr: "تركيب سقف الكوخ.",
    ),
    Level(
      number: 3,
      goals: [LevelGoal(LevelGoalType.gems, 4)],
      rewardCoins: 50,
      storyEn: "I found gems! Each one builds something special.",
      storyAr: "لقيت جواهر! كل واحدة بتبني حاجة خاصة.",
      villageBuildEn: "A garden of crystals.",
      villageBuildAr: "حديقة بلورات.",
    ),
    Level(
      number: 4,
      goals: [LevelGoal(LevelGoalType.stars, 12), LevelGoal(LevelGoalType.gems, 5)],
      rewardCoins: 60,
      storyEn: "The villagers are returning! Let's keep building.",
      storyAr: "السكان رجعوا للقرية! نكمّل البناء.",
      villageBuildEn: "First neighbor's house.",
      villageBuildAr: "بيت أول جار.",
    ),
    Level(
      number: 5,
      goals: [LevelGoal(LevelGoalType.diamonds, 3)],
      rewardCoins: 80,
      storyEn: "Diamonds! These are rare and powerful.",
      storyAr: "الماس! ده نادر وقوي جداً.",
      villageBuildEn: "A diamond fountain in the square.",
      villageBuildAr: "نافورة ماسية في الميدان.",
    ),
    Level(
      number: 6,
      goals: [LevelGoal(LevelGoalType.stars, 15), LevelGoal(LevelGoalType.lines, 10)],
      rewardCoins: 70,
      storyEn: "Look at how bright the village is now!",
      storyAr: "بصي القرية بقت منوّرة إزاي!",
      villageBuildEn: "Streetlights along the path.",
      villageBuildAr: "إنارة الشارع الرئيسي.",
    ),
    Level(
      number: 7,
      goals: [LevelGoal(LevelGoalType.gems, 8), LevelGoal(LevelGoalType.diamonds, 2)],
      rewardCoins: 90,
      storyEn: "We need a market for the villagers!",
      storyAr: "محتاجين سوق للسكان!",
      villageBuildEn: "Marketplace with colorful stalls.",
      villageBuildAr: "سوق بمحلات ملوّنة.",
    ),
    Level(
      number: 8,
      goals: [LevelGoal(LevelGoalType.score, 5000)],
      rewardCoins: 80,
      storyEn: "Let's break a record together!",
      storyAr: "نكسر رقم قياسي مع بعض!",
      villageBuildEn: "A scoreboard at the village entrance.",
      villageBuildAr: "لوحة تسجيلات على باب القرية.",
    ),
    Level(
      number: 9,
      goals: [LevelGoal(LevelGoalType.stars, 20), LevelGoal(LevelGoalType.gems, 10), LevelGoal(LevelGoalType.diamonds, 4)],
      rewardCoins: 120,
      storyEn: "Big mission! All three resources at once.",
      storyAr: "مهمة كبيرة! تجمع التلاتة سوا.",
      villageBuildEn: "The village hall begins.",
      villageBuildAr: "بداية بناء قاعة القرية.",
    ),
    Level(
      number: 10,
      goals: [LevelGoal(LevelGoalType.diamonds, 8), LevelGoal(LevelGoalType.lines, 15)],
      rewardCoins: 200,
      storyEn: "BOSS LEVEL! Show me what you've got!",
      storyAr: "ليفل صعب! ورّيني هتعمل إيه!",
      villageBuildEn: "🏰 The grand tower is built!",
      villageBuildAr: "🏰 البرج الكبير اتبنى!",
    ),
    Level(
      number: 11,
      goals: [LevelGoal(LevelGoalType.stars, 25)],
      rewardCoins: 90,
      storyEn: "More travelers are arriving!",
      storyAr: "مسافرين جداد بيوصلوا!",
      villageBuildEn: "An inn for visitors.",
      villageBuildAr: "فندق للزوار.",
    ),
    Level(
      number: 12,
      goals: [LevelGoal(LevelGoalType.gems, 12), LevelGoal(LevelGoalType.lines, 12)],
      rewardCoins: 100,
      storyEn: "The wizard wants jewels for his spells.",
      storyAr: "الساحر عايز جواهر لتعويذاته.",
      villageBuildEn: "Wizard's tower glowing.",
      villageBuildAr: "برج الساحر بينوّر.",
    ),
    Level(
      number: 13,
      goals: [LevelGoal(LevelGoalType.diamonds, 5), LevelGoal(LevelGoalType.score, 8000)],
      rewardCoins: 130,
      storyEn: "A treasure chest awaits!",
      storyAr: "صندوق كنز مستنّيك!",
      villageBuildEn: "Treasure room unlocked.",
      villageBuildAr: "غرفة الكنز مفتوحة.",
    ),
    Level(
      number: 14,
      goals: [LevelGoal(LevelGoalType.stars, 30), LevelGoal(LevelGoalType.gems, 15)],
      rewardCoins: 110,
      storyEn: "A festival is coming!",
      storyAr: "في مهرجان جاي!",
      villageBuildEn: "Festival decorations everywhere.",
      villageBuildAr: "زينة المهرجان في كل حتة.",
    ),
    Level(
      number: 15,
      goals: [LevelGoal(LevelGoalType.diamonds, 10)],
      rewardCoins: 150,
      storyEn: "Halfway there! The village is shining.",
      storyAr: "في النص! القرية بقت لمّاعة.",
      villageBuildEn: "A diamond statue in the center.",
      villageBuildAr: "تمثال ماس في النص.",
    ),
    Level(
      number: 16,
      goals: [LevelGoal(LevelGoalType.stars, 35), LevelGoal(LevelGoalType.lines, 20)],
      rewardCoins: 130,
      storyEn: "We need a bridge to cross the river.",
      storyAr: "محتاجين كوبري نعدّي النهر.",
      villageBuildEn: "Stone bridge complete.",
      villageBuildAr: "الكوبري الحجري اتخلص.",
    ),
    Level(
      number: 17,
      goals: [LevelGoal(LevelGoalType.gems, 18), LevelGoal(LevelGoalType.diamonds, 6)],
      rewardCoins: 140,
      storyEn: "Royal guards are visiting!",
      storyAr: "حرس ملكي بيزور القرية!",
      villageBuildEn: "Castle gates standing tall.",
      villageBuildAr: "بوابات قصر شامخة.",
    ),
    Level(
      number: 18,
      goals: [LevelGoal(LevelGoalType.score, 12000)],
      rewardCoins: 120,
      storyEn: "Time for a high score, Lucy says!",
      storyAr: "وقت رقم قياسي جديد، لوسي بتقول!",
      villageBuildEn: "Trophy display.",
      villageBuildAr: "خزانة الكؤوس.",
    ),
    Level(
      number: 19,
      goals: [LevelGoal(LevelGoalType.stars, 40), LevelGoal(LevelGoalType.gems, 20), LevelGoal(LevelGoalType.diamonds, 8)],
      rewardCoins: 180,
      storyEn: "Almost finished! Three goals at once.",
      storyAr: "قربنا نخلص! تلات أهداف مع بعض.",
      villageBuildEn: "The garden is in full bloom.",
      villageBuildAr: "الحديقة مزهرة كاملة.",
    ),
    Level(
      number: 20,
      goals: [LevelGoal(LevelGoalType.diamonds, 15), LevelGoal(LevelGoalType.lines, 25)],
      rewardCoins: 300,
      storyEn: "BOSS LEVEL! The grand finale of phase 1.",
      storyAr: "ليفل صعب! نهاية المرحلة الأولى.",
      villageBuildEn: "🎆 Phase 1 complete! Lucy's village glows!",
      villageBuildAr: "🎆 المرحلة الأولى خلصت! القرية بتلمع!",
    ),
    Level(
      number: 21,
      goals: [LevelGoal(LevelGoalType.stars, 50)],
      rewardCoins: 140,
      storyEn: "Phase 2! Let's expand the village.",
      storyAr: "المرحلة 2! نكبّر القرية.",
      villageBuildEn: "New farmland.",
      villageBuildAr: "مزارع جديدة.",
    ),
    Level(
      number: 22,
      goals: [LevelGoal(LevelGoalType.gems, 25), LevelGoal(LevelGoalType.lines, 25)],
      rewardCoins: 150,
      storyEn: "A school for the children!",
      storyAr: "مدرسة للأطفال!",
      villageBuildEn: "School ringing its bell.",
      villageBuildAr: "المدرسة بتدق جرسها.",
    ),
    Level(
      number: 23,
      goals: [LevelGoal(LevelGoalType.diamonds, 12), LevelGoal(LevelGoalType.score, 15000)],
      rewardCoins: 170,
      storyEn: "Ancient magic awakens.",
      storyAr: "سحر قديم بيفوق.",
      villageBuildEn: "Magical orbs floating.",
      villageBuildAr: "كرات سحرية بتطير.",
    ),
    Level(
      number: 24,
      goals: [LevelGoal(LevelGoalType.stars, 60), LevelGoal(LevelGoalType.gems, 30)],
      rewardCoins: 160,
      storyEn: "The harvest is here.",
      storyAr: "الحصاد جه.",
      villageBuildEn: "Storehouse filled.",
      villageBuildAr: "المخزن اتملى.",
    ),
    Level(
      number: 25,
      goals: [LevelGoal(LevelGoalType.diamonds, 18)],
      rewardCoins: 200,
      storyEn: "A precious quest.",
      storyAr: "مهمة ثمينة.",
      villageBuildEn: "Royal jeweler's shop opens.",
      villageBuildAr: "محل المجوهرات الملكي بيفتح.",
    ),
    Level(
      number: 26,
      goals: [LevelGoal(LevelGoalType.stars, 70), LevelGoal(LevelGoalType.lines, 30)],
      rewardCoins: 180,
      storyEn: "Stargazers gather here.",
      storyAr: "المنجمين بيتجمعوا هنا.",
      villageBuildEn: "Observatory dome.",
      villageBuildAr: "قبة المرصد.",
    ),
    Level(
      number: 27,
      goals: [LevelGoal(LevelGoalType.gems, 35), LevelGoal(LevelGoalType.diamonds, 10)],
      rewardCoins: 190,
      storyEn: "An enchanted forest grows.",
      storyAr: "غابة سحرية بتنمو.",
      villageBuildEn: "Glowing forest path.",
      villageBuildAr: "ممر الغابة المنوّر.",
    ),
    Level(
      number: 28,
      goals: [LevelGoal(LevelGoalType.score, 20000)],
      rewardCoins: 180,
      storyEn: "Show your mastery!",
      storyAr: "ورّينا مهاراتك!",
      villageBuildEn: "Hall of fame.",
      villageBuildAr: "قاعة المشاهير.",
    ),
    Level(
      number: 29,
      goals: [LevelGoal(LevelGoalType.stars, 80), LevelGoal(LevelGoalType.gems, 40), LevelGoal(LevelGoalType.diamonds, 15)],
      rewardCoins: 250,
      storyEn: "One last big push before the final boss!",
      storyAr: "آخر دفعة كبيرة قبل البوس النهائي!",
      villageBuildEn: "Royal banners hoisted.",
      villageBuildAr: "أعلام ملكية ترتفع.",
    ),
    Level(
      number: 30,
      goals: [LevelGoal(LevelGoalType.diamonds, 25), LevelGoal(LevelGoalType.lines, 40)],
      rewardCoins: 500,
      storyEn: "FINAL BOSS! Lucy's village will be legendary.",
      storyAr: "البوس النهائي! قرية لوسي هتبقى أسطورية.",
      villageBuildEn: "👑 LEGENDARY VILLAGE COMPLETE! Lucy crowns you a hero.",
      villageBuildAr: "👑 القرية الأسطورية كاملة! لوسي بتكرّمك كبطل.",
    ),
  ];

  static Level get(int number) {
    if (number < 1) return all.first;
    if (number > all.length) return all.last;
    return all[number - 1];
  }
}
