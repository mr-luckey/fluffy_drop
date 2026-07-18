import '../entities/board_state.dart';
import '../entities/fluffy.dart';
import 'clear_well_if_full.dart';

class UseClawResult {
  const UseClawResult({
    required this.state,
    required this.absorbed,
    required this.cleared,
  });

  final BoardState state;
  final bool absorbed;
  final bool cleared;
}

class UseClaw {
  const UseClaw({
    ClearWellIfFull? clearWellIfFull,
  }) : _clearWellIfFull = clearWellIfFull ?? const ClearWellIfFull();

  final ClearWellIfFull _clearWellIfFull;

  /// Moves one matching fluffy into [wellId] when capacity allows.
  UseClawResult call({
    required BoardState state,
    required String wellId,
    required String fluffyId,
  }) {
    final well = state.wellById(wellId);
    final fluffy = state.fluffyById(fluffyId);

    if (well == null || fluffy == null) {
      return UseClawResult(state: state, absorbed: false, cleared: false);
    }

    if (fluffy.color != well.color || well.remainingCapacity <= 0) {
      return UseClawResult(state: state, absorbed: false, cleared: false);
    }

    var updatedState = _removeFluffy(state: state, fluffy: fluffy);

    updatedState = updatedState.copyWith(
      wells: updatedState.wells
          .map(
            (candidate) => candidate.id == wellId
                ? candidate.copyWith(filled: candidate.filled + 1)
                : candidate,
          )
          .toList(),
    );

    final updatedWell = updatedState.wellById(wellId)!;
    final clearResult = _clearWellIfFull(
      state: updatedState,
      well: updatedWell,
    );

    return UseClawResult(
      state: clearResult.state,
      absorbed: true,
      cleared: clearResult.cleared,
    );
  }

  BoardState _removeFluffy({
    required BoardState state,
    required Fluffy fluffy,
  }) {
    if (fluffy.isOnBoard) {
      return state.copyWith(
        fluffies:
            state.fluffies.where((candidate) => candidate.id != fluffy.id).toList(),
      );
    }

    final updatedQueues = state.queues
        .map(
          (queue) => queue.copyWith(
            fluffies: queue.fluffies
                .where((candidate) => candidate.id != fluffy.id)
                .toList(),
          ),
        )
        .toList();

    return state.copyWith(queues: updatedQueues);
  }
}
