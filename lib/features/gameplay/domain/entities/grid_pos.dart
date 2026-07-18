import 'package:equatable/equatable.dart';

class GridPos extends Equatable {
  const GridPos({required this.r, required this.c});

  final int r;
  final int c;

  GridPos operator +(GridPos other) => GridPos(r: r + other.r, c: c + other.c);

  GridPos operator -(GridPos other) => GridPos(r: r - other.r, c: c - other.c);

  Map<String, int> toJson() => {'r': r, 'c': c};

  factory GridPos.fromJson(Map<String, dynamic> json) {
    return GridPos(
      r: json['r'] as int,
      c: json['c'] as int,
    );
  }

  @override
  List<Object?> get props => [r, c];
}
