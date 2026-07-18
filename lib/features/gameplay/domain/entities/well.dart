import 'package:equatable/equatable.dart';

import 'fluffy_color.dart';
import 'grid_pos.dart';

class Well extends Equatable {
  const Well({
    required this.id,
    required this.color,
    required this.shape,
    required this.origin,
    required this.capacity,
    this.filled = 0,
  });

  final String id;
  final FluffyColor color;
  final List<GridPos> shape;
  final GridPos origin;
  final int capacity;
  final int filled;

  List<GridPos> get cells => shape.map((offset) => origin + offset).toList();

  int get remainingCapacity => capacity - filled;

  Well copyWith({
    String? id,
    FluffyColor? color,
    List<GridPos>? shape,
    GridPos? origin,
    int? capacity,
    int? filled,
  }) {
    return Well(
      id: id ?? this.id,
      color: color ?? this.color,
      shape: shape ?? this.shape,
      origin: origin ?? this.origin,
      capacity: capacity ?? this.capacity,
      filled: filled ?? this.filled,
    );
  }

  @override
  List<Object?> get props => [id, color, shape, origin, capacity, filled];
}
