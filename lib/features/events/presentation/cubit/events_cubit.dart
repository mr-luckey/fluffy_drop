import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EventsState extends Equatable {
  const EventsState({this.selectedIndex = 0});

  final int selectedIndex;

  @override
  List<Object?> get props => [selectedIndex];
}

class EventsCubit extends Cubit<EventsState> {
  EventsCubit() : super(const EventsState());

  void select(int index) => emit(EventsState(selectedIndex: index));
}
