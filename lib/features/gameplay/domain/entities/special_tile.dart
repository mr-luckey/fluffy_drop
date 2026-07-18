import 'package:equatable/equatable.dart';

import 'grid_pos.dart';

enum SpecialTileType { arrowSlide, mystery }

enum SlideAxis { horizontal, vertical }

class SpecialTile extends Equatable {
  const SpecialTile({
    required this.type,
    required this.cells,
    this.axis,
  });

  final SpecialTileType type;
  final List<GridPos> cells;
  final SlideAxis? axis;

  SpecialTile copyWith({
    SpecialTileType? type,
    List<GridPos>? cells,
    SlideAxis? axis,
    bool clearAxis = false,
  }) {
    return SpecialTile(
      type: type ?? this.type,
      cells: cells ?? this.cells,
      axis: clearAxis ? null : (axis ?? this.axis),
    );
  }

  @override
  List<Object?> get props => [type, cells, axis];
}
