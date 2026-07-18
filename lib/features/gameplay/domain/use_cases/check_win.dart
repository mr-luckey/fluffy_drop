import '../entities/board_state.dart';

class CheckWin {
  const CheckWin();

  /// True when no fluffies remain on the board or in queues.
  bool call(BoardState state) {
    if (state.fluffies.isNotEmpty) {
      return false;
    }

    for (final queue in state.queues) {
      if (queue.fluffies.isNotEmpty) {
        return false;
      }
    }

    return true;
  }
}
