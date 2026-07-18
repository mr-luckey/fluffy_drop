import 'package:equatable/equatable.dart';

class PlayerProgress extends Equatable {
  const PlayerProgress({
    required this.currentUnlock,
    required this.clearedIds,
    required this.coins,
    required this.magnetCount,
    required this.clawCount,
    required this.magnetUnlocked,
    required this.clawUnlocked,
    this.spinTickets = 0,
    this.adsRemoved = false,
  });

  final int currentUnlock;
  final Set<int> clearedIds;
  final int coins;
  final int magnetCount;
  final int clawCount;
  final bool magnetUnlocked;
  final bool clawUnlocked;
  final int spinTickets;
  final bool adsRemoved;

  factory PlayerProgress.initial() => const PlayerProgress(
        currentUnlock: 1,
        clearedIds: {},
        coins: 100,
        magnetCount: 0,
        clawCount: 0,
        magnetUnlocked: false,
        clawUnlocked: false,
      );

  bool isUnlocked(int levelId) =>
      levelId == 1 || clearedIds.contains(levelId - 1);

  bool isCleared(int levelId) => clearedIds.contains(levelId);

  PlayerProgress copyWith({
    int? currentUnlock,
    Set<int>? clearedIds,
    int? coins,
    int? magnetCount,
    int? clawCount,
    bool? magnetUnlocked,
    bool? clawUnlocked,
    int? spinTickets,
    bool? adsRemoved,
  }) {
    return PlayerProgress(
      currentUnlock: currentUnlock ?? this.currentUnlock,
      clearedIds: clearedIds ?? this.clearedIds,
      coins: coins ?? this.coins,
      magnetCount: magnetCount ?? this.magnetCount,
      clawCount: clawCount ?? this.clawCount,
      magnetUnlocked: magnetUnlocked ?? this.magnetUnlocked,
      clawUnlocked: clawUnlocked ?? this.clawUnlocked,
      spinTickets: spinTickets ?? this.spinTickets,
      adsRemoved: adsRemoved ?? this.adsRemoved,
    );
  }

  @override
  List<Object?> get props => [
        currentUnlock,
        clearedIds,
        coins,
        magnetCount,
        clawCount,
        magnetUnlocked,
        clawUnlocked,
        spinTickets,
        adsRemoved,
      ];
}
