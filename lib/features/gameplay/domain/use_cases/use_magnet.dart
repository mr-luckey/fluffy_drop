import '../entities/board_state.dart';
import '../entities/fluffy.dart';
import 'clear_well_if_full.dart';

class UseMagnetResult {
  const UseMagnetResult({
    required this.state,
    required this.absorbedCount,
    required this.cleared,
  });

  final BoardState state;
  final int absorbedCount;
  final bool cleared;
}

class UseMagnet {
  const UseMagnet({
    ClearWellIfFull? clearWellIfFull,
  }) : _clearWellIfFull = clearWellIfFull ?? const ClearWellIfFull();

  final ClearWellIfFull _clearWellIfFull;

  /// Pulls all same-color fluffies from the board and queues into [wellId]
  /// up to the well's remaining capacity.
  UseMagnetResult call({
    required BoardState state,
    required String wellId,
  }) {
    final well = state.wellById(wellId);
    if (well == null) {
      return UseMagnetResult(state: state, absorbedCount: 0, cleared: false);
    }

    var remainingCapacity = well.remainingCapacity;
    if (remainingCapacity <= 0) {
      return UseMagnetResult(state: state, absorbedCount: 0, cleared: false);
    }

    final boardTargets = state.fluffies
        .where((fluffy) => fluffy.color == well.color)
        .toList();

    final queueTargets = <Fluffy>[];
    for (final queue in state.queues) {
      queueTargets.addAll(
        queue.fluffies.where((fluffy) => fluffy.color == well.color),
      );
    }

    final targets = [...boardTargets, ...queueTargets];
    if (targets.isEmpty) {
      return UseMagnetResult(state: state, absorbedCount: 0, cleared: false);
    }

    final toAbsorb = targets.take(remainingCapacity).toList();
    final absorbedIds = toAbsorb.map((fluffy) => fluffy.id).toSet();

    final remainingBoardFluffies = state.fluffies
        .where((fluffy) => !absorbedIds.contains(fluffy.id))
        .toList();

    final updatedQueues = state.queues
        .map(
          (queue) => queue.copyWith(
            fluffies: queue.fluffies
                .where((fluffy) => !absorbedIds.contains(fluffy.id))
                .toList(),
          ),
        )
        .toList();

    var updatedState = state.copyWith(
      fluffies: remainingBoardFluffies,
      queues: updatedQueues,
    );

    final updatedWell = updatedState.wellById(wellId)!;
    updatedState = updatedState.copyWith(
      wells: updatedState.wells
          .map(
            (candidate) => candidate.id == wellId
                ? candidate.copyWith(filled: updatedWell.filled + toAbsorb.length)
                : candidate,
          )
          .toList(),
    );

    final clearedWell = updatedState.wellById(wellId)!;
    final clearResult = _clearWellIfFull(
      state: updatedState,
      well: clearedWell,
    );

    return UseMagnetResult(
      state: clearResult.state,
      absorbedCount: toAbsorb.length,
      cleared: clearResult.cleared,
    );
  }
}
