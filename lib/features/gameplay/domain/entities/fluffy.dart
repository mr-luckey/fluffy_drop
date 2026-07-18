import 'package:equatable/equatable.dart';

import 'fluffy_color.dart';
import 'grid_pos.dart';

class Fluffy extends Equatable {
  const Fluffy({
    required this.id,
    required this.color,
    this.cell,
    this.queueId,
  });

  final String id;
  final FluffyColor color;
  final GridPos? cell;
  final String? queueId;

  bool get isOnBoard => cell != null;

  bool get isInQueue => queueId != null;

  Fluffy copyWith({
    String? id,
    FluffyColor? color,
    GridPos? cell,
    String? queueId,
    bool clearCell = false,
    bool clearQueueId = false,
  }) {
    return Fluffy(
      id: id ?? this.id,
      color: color ?? this.color,
      cell: clearCell ? null : (cell ?? this.cell),
      queueId: clearQueueId ? null : (queueId ?? this.queueId),
    );
  }

  @override
  List<Object?> get props => [id, color, cell, queueId];
}
