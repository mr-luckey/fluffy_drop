import '../entities/board_state.dart';
import '../entities/grid_pos.dart';
import '../use_cases/absorb_fluffies.dart';
import '../use_cases/check_win.dart';
import '../use_cases/clear_well_if_full.dart';
import '../use_cases/spill_queues.dart';
import '../use_cases/try_move_well.dart';
import '../use_cases/use_claw.dart';
import '../use_cases/use_magnet.dart';

class BoardRulesResult {
  const BoardRulesResult({
    required this.state,
    required this.moved,
    required this.absorbedCount,
    required this.cleared,
    required this.won,
    this.failed = false,
    this.spilledCount = 0,
  });

  final BoardState state;
  final bool moved;
  final int absorbedCount;
  final bool cleared;
  final bool won;
  /// True when a well covered a bomb — level failed.
  final bool failed;
  final int spilledCount;
}

class BoardRulesEngine {
  const BoardRulesEngine({
    TryMoveWell? tryMoveWell,
    AbsorbFluffies? absorbFluffies,
    ClearWellIfFull? clearWellIfFull,
    CheckWin? checkWin,
    UseMagnet? useMagnet,
    UseClaw? useClaw,
    SpillQueues? spillQueues,
  })  : _tryMoveWell = tryMoveWell ?? const TryMoveWell(),
        _absorbFluffies = absorbFluffies ?? const AbsorbFluffies(),
        _clearWellIfFull = clearWellIfFull ?? const ClearWellIfFull(),
        _checkWin = checkWin ?? const CheckWin(),
        _useMagnet = useMagnet ?? const UseMagnet(),
        _useClaw = useClaw ?? const UseClaw(),
        _spillQueues = spillQueues ?? const SpillQueues();

  final TryMoveWell _tryMoveWell;
  final AbsorbFluffies _absorbFluffies;
  final ClearWellIfFull _clearWellIfFull;
  final CheckWin _checkWin;
  final UseMagnet _useMagnet;
  final UseClaw _useClaw;
  final SpillQueues _spillQueues;

  BoardRulesResult tryMove({
    required BoardState state,
    required String wellId,
    required GridPos delta,
  }) {
    final movedState = _tryMoveWell(
      state: state,
      wellId: wellId,
      delta: delta,
    );
    if (identical(movedState, state)) {
      return BoardRulesResult(
        state: state,
        moved: false,
        absorbedCount: 0,
        cleared: false,
        won: _checkWin(state),
      );
    }

    if (_wellHitsBomb(movedState, wellId)) {
      return BoardRulesResult(
        state: movedState,
        moved: true,
        absorbedCount: 0,
        cleared: false,
        won: false,
        failed: true,
      );
    }

    final resolved = _resolveAfterChange(movedState, focusWellId: wellId);
    return BoardRulesResult(
      state: resolved.state,
      moved: true,
      absorbedCount: resolved.absorbedCount,
      cleared: resolved.cleared,
      won: resolved.won,
      spilledCount: resolved.spilledCount,
    );
  }

  BoardRulesResult applyMagnet({
    required BoardState state,
    required String wellId,
  }) {
    final magnetResult = _useMagnet(state: state, wellId: wellId);
    final resolved =
        _resolveAfterChange(magnetResult.state, focusWellId: wellId);
    return BoardRulesResult(
      state: resolved.state,
      moved: false,
      absorbedCount: magnetResult.absorbedCount + resolved.absorbedCount,
      cleared: magnetResult.cleared || resolved.cleared,
      won: resolved.won,
      spilledCount: resolved.spilledCount,
    );
  }

  BoardRulesResult applyClaw({
    required BoardState state,
    required String wellId,
    required String fluffyId,
  }) {
    final clawResult = _useClaw(
      state: state,
      wellId: wellId,
      fluffyId: fluffyId,
    );
    final resolved = _resolveAfterChange(clawResult.state, focusWellId: wellId);
    return BoardRulesResult(
      state: resolved.state,
      moved: false,
      absorbedCount: (clawResult.absorbed ? 1 : 0) + resolved.absorbedCount,
      cleared: clawResult.cleared || resolved.cleared,
      won: resolved.won,
      spilledCount: resolved.spilledCount,
    );
  }

  bool _wellHitsBomb(BoardState state, String wellId) {
    final well = state.wellById(wellId);
    if (well == null) return false;
    for (final cell in well.cells) {
      if (state.isBomb(cell)) return true;
    }
    return false;
  }

  /// Absorb → clear → spill queues → repeat (chain reactions).
  ({
    BoardState state,
    int absorbedCount,
    bool cleared,
    bool won,
    int spilledCount,
  }) _resolveAfterChange(
    BoardState state, {
    String? focusWellId,
  }) {
    var current = state;
    var absorbedTotal = 0;
    var clearedAny = false;
    var spilledTotal = 0;

    for (var round = 0; round < 20; round++) {
      var changed = false;

      final wellIds = <String>[
        if (focusWellId != null) focusWellId,
        ...current.wells.map((w) => w.id),
      ];
      final seen = <String>{};

      for (final id in wellIds) {
        if (!seen.add(id)) continue;
        final well = current.wellById(id);
        if (well == null) continue;

        final absorb = _absorbFluffies(state: current, well: well);
        if (absorb.absorbedCount > 0) {
          absorbedTotal += absorb.absorbedCount;
          current = absorb.state;
          changed = true;
        }

        final still = current.wellById(id);
        if (still == null) continue;
        final clear = _clearWellIfFull(state: current, well: still);
        if (clear.cleared) {
          clearedAny = true;
          current = clear.state;
          changed = true;
        }
      }

      final spill = _spillQueues(current);
      if (spill.spilledCount > 0) {
        spilledTotal += spill.spilledCount;
        current = spill.state;
        changed = true;
      }

      if (!changed) break;
    }

    return (
      state: current,
      absorbedCount: absorbedTotal,
      cleared: clearedAny,
      won: _checkWin(current),
      spilledCount: spilledTotal,
    );
  }
}
