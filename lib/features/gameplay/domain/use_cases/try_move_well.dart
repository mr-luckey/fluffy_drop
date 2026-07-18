import '../entities/board_state.dart';
import '../entities/grid_pos.dart';
import '../entities/well.dart';

class TryMoveWell {
  const TryMoveWell();

  /// Returns [BoardState] with the well translated by [delta] when valid.
  /// Returns the original state unchanged when the move is illegal.
  BoardState call({
    required BoardState state,
    required String wellId,
    required GridPos delta,
  }) {
    final well = state.wellById(wellId);
    if (well == null) {
      return state;
    }

    if (!_canMoveWell(state: state, well: well, delta: delta)) {
      return state;
    }

    final updatedWells = state.wells
        .map(
          (candidate) => candidate.id == wellId
              ? candidate.copyWith(origin: candidate.origin + delta)
              : candidate,
        )
        .toList();

    return state.copyWith(wells: updatedWells);
  }

  bool _canMoveWell({
    required BoardState state,
    required Well well,
    required GridPos delta,
  }) {
    if (delta.r == 0 && delta.c == 0) {
      return false;
    }

    final newCells = well.shape
        .map((offset) => well.origin + offset + delta)
        .toList();

    for (final cell in newCells) {
      if (!_isInBounds(state: state, cell: cell)) {
        return false;
      }
      // Rocks / walls block movement.
      if (state.isRock(cell)) {
        return false;
      }
    }

    for (final other in state.wells) {
      if (other.id == well.id) {
        continue;
      }
      if (_cellsOverlap(newCells, other.cells)) {
        return false;
      }
    }

    // Mismatched-color fluffies act as soft obstacles (must clear path).
    for (final fluffy in state.fluffies) {
      final cell = fluffy.cell;
      if (cell == null) continue;
      if (!_cellsOverlap(newCells, [cell])) continue;
      if (fluffy.color != well.color) {
        return false;
      }
    }

    return true;
  }

  bool _isInBounds({required BoardState state, required GridPos cell}) {
    return cell.r >= 0 &&
        cell.r < state.rows &&
        cell.c >= 0 &&
        cell.c < state.cols;
  }

  bool _cellsOverlap(List<GridPos> a, List<GridPos> b) {
    for (final cell in a) {
      if (b.any((other) => other == cell)) {
        return true;
      }
    }
    return false;
  }
}
