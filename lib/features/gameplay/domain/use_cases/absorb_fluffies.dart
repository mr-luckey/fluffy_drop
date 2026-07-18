import '../entities/board_state.dart';
import '../entities/well.dart';

class AbsorbFluffiesResult {
  const AbsorbFluffiesResult({
    required this.state,
    required this.absorbedCount,
  });

  final BoardState state;
  final int absorbedCount;
}

class AbsorbFluffies {
  const AbsorbFluffies();

  /// Absorbs same-color board fluffies occupying [well] cells.
  AbsorbFluffiesResult call({
    required BoardState state,
    required Well well,
  }) {
    final wellCells = well.cells.toSet();
    final absorbable = state.fluffies.where((fluffy) {
      final cell = fluffy.cell;
      return cell != null &&
          fluffy.color == well.color &&
          wellCells.contains(cell);
    }).toList();

    if (absorbable.isEmpty) {
      return AbsorbFluffiesResult(state: state, absorbedCount: 0);
    }

    final room = well.remainingCapacity;
    if (room <= 0) {
      return AbsorbFluffiesResult(state: state, absorbedCount: 0);
    }
    final toAbsorb = absorbable.take(room).toList();

    final absorbedIds = toAbsorb.map((fluffy) => fluffy.id).toSet();
    final remainingFluffies = state.fluffies
        .where((fluffy) => !absorbedIds.contains(fluffy.id))
        .toList();

    final updatedWells = state.wells
        .map(
          (candidate) => candidate.id == well.id
              ? candidate.copyWith(filled: candidate.filled + toAbsorb.length)
              : candidate,
        )
        .toList();

    return AbsorbFluffiesResult(
      state: state.copyWith(
        wells: updatedWells,
        fluffies: remainingFluffies,
      ),
      absorbedCount: toAbsorb.length,
    );
  }
}
