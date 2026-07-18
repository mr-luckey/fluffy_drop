import '../entities/board_state.dart';
import '../entities/well.dart';

class ClearWellResult {
  const ClearWellResult({
    required this.state,
    required this.cleared,
  });

  final BoardState state;
  final bool cleared;
}

class ClearWellIfFull {
  const ClearWellIfFull();

  ClearWellResult call({
    required BoardState state,
    required Well well,
  }) {
    if (well.filled < well.capacity) {
      return ClearWellResult(state: state, cleared: false);
    }

    final remainingWells =
        state.wells.where((candidate) => candidate.id != well.id).toList();

    return ClearWellResult(
      state: state.copyWith(wells: remainingWells),
      cleared: true,
    );
  }
}
