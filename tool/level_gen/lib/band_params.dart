/// Difficulty bands for Fluffy Drop.
/// L1–2 only are simple tutorials; L3+ ramp into real hard puzzles.
class BandParams {
  const BandParams({
    required this.name,
    required this.start,
    required this.end,
    required this.minColors,
    required this.maxColors,
    required this.minSize,
    required this.maxSize,
    required this.minQueues,
    required this.maxQueues,
    required this.allowArrow,
    required this.allowMystery,
    required this.moveBudget,
    required this.gateChance,
    required this.blockedChance,
    required this.polyChance,
  });

  final String name;
  final int start;
  final int end;
  final int minColors;
  final int maxColors;
  final int minSize;
  final int maxSize;
  final int minQueues;
  final int maxQueues;
  final bool allowArrow;
  final bool allowMystery;
  final int moveBudget;
  final double gateChance;
  final double blockedChance;
  final double polyChance;

  static const bands = [
    // Only first 2 levels are simple.
    BandParams(
      name: 'tutorial',
      start: 1,
      end: 2,
      minColors: 1,
      maxColors: 1,
      minSize: 4,
      maxSize: 4,
      minQueues: 0,
      maxQueues: 0,
      allowArrow: false,
      allowMystery: false,
      moveBudget: 6,
      gateChance: 0,
      blockedChance: 0,
      polyChance: 0,
    ),
    // From L3 — real puzzles, already hard.
    BandParams(
      name: 'easy',
      start: 3,
      end: 80,
      minColors: 2,
      maxColors: 3,
      minSize: 5,
      maxSize: 6,
      minQueues: 0,
      maxQueues: 1,
      allowArrow: false,
      allowMystery: false,
      moveBudget: 28,
      gateChance: 0.85,
      blockedChance: 0.35,
      polyChance: 0.45,
    ),
    BandParams(
      name: 'normal',
      start: 81,
      end: 180,
      minColors: 3,
      maxColors: 4,
      minSize: 6,
      maxSize: 7,
      minQueues: 1,
      maxQueues: 2,
      allowArrow: true,
      allowMystery: false,
      moveBudget: 40,
      gateChance: 0.95,
      blockedChance: 0.5,
      polyChance: 0.6,
    ),
    BandParams(
      name: 'hard',
      start: 181,
      end: 300,
      minColors: 4,
      maxColors: 5,
      minSize: 7,
      maxSize: 8,
      minQueues: 2,
      maxQueues: 3,
      allowArrow: true,
      allowMystery: true,
      moveBudget: 55,
      gateChance: 1.0,
      blockedChance: 0.65,
      polyChance: 0.7,
    ),
    BandParams(
      name: 'veryHard',
      start: 301,
      end: 400,
      minColors: 5,
      maxColors: 6,
      minSize: 8,
      maxSize: 8,
      minQueues: 3,
      maxQueues: 4,
      allowArrow: true,
      allowMystery: true,
      moveBudget: 70,
      gateChance: 1.0,
      blockedChance: 0.75,
      polyChance: 0.8,
    ),
    BandParams(
      name: 'expert',
      start: 401,
      end: 500,
      minColors: 6,
      maxColors: 8,
      minSize: 8,
      maxSize: 8,
      minQueues: 3,
      maxQueues: 4,
      allowArrow: true,
      allowMystery: true,
      moveBudget: 90,
      gateChance: 1.0,
      blockedChance: 0.85,
      polyChance: 0.9,
    ),
  ];

  static BandParams forLevel(int id) {
    return bands.firstWhere((b) => id >= b.start && id <= b.end);
  }
}
