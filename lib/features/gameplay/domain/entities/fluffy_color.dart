import 'package:equatable/equatable.dart';

/// Indexed fluffy/well color. Level N uses colors `c0`..`c{N-1}`.
class FluffyColor extends Equatable {
  const FluffyColor(this.index);

  /// 0-based color id.
  final int index;

  String get name => 'c$index';

  static const _legacy = <String, int>{
    'yellow': 0,
    'pink': 1,
    'blue': 2,
    'green': 3,
    'purple': 4,
    'red': 5,
    'orange': 6,
    'white': 7,
    'cyan': 8,
  };

  static const yellow = FluffyColor(0);
  static const pink = FluffyColor(1);
  static const blue = FluffyColor(2);
  static const green = FluffyColor(3);
  static const purple = FluffyColor(4);
  static const red = FluffyColor(5);
  static const orange = FluffyColor(6);
  static const white = FluffyColor(7);
  static const cyan = FluffyColor(8);

  static FluffyColor fromString(String value) {
    final legacy = _legacy[value];
    if (legacy != null) return FluffyColor(legacy);
    if (value.startsWith('c')) {
      return FluffyColor(int.parse(value.substring(1)));
    }
    throw ArgumentError('Unknown FluffyColor: $value');
  }

  String toJson() => name;

  @override
  List<Object?> get props => [index];
}
