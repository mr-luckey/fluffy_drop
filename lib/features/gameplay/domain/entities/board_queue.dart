import 'package:equatable/equatable.dart';

import 'fluffy.dart';

enum QueueEdge { top, left, right, bottom }

class BoardQueue extends Equatable {
  const BoardQueue({
    required this.id,
    required this.edge,
    required this.index,
    required this.fluffies,
    this.badgeCount = 0,
  });

  final String id;
  final QueueEdge edge;
  final int index;
  final List<Fluffy> fluffies;
  final int badgeCount;

  BoardQueue copyWith({
    String? id,
    QueueEdge? edge,
    int? index,
    List<Fluffy>? fluffies,
    int? badgeCount,
  }) {
    return BoardQueue(
      id: id ?? this.id,
      edge: edge ?? this.edge,
      index: index ?? this.index,
      fluffies: fluffies ?? this.fluffies,
      badgeCount: badgeCount ?? this.badgeCount,
    );
  }

  @override
  List<Object?> get props => [id, edge, index, fluffies, badgeCount];
}
