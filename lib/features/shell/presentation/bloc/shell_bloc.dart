// lib/features/shell/presentation/bloc/shell_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'shell_event.dart';
import 'shell_state.dart';

class ShellBloc extends Bloc<ShellEvent, ShellState> {
  ShellBloc() : super(const ShellState()) {
    on<ShellEvent>((event, emit) {
      event.map(
        tabChanged: (e) => emit(state.copyWith(currentIndex: e.index)),
        unreadCountChanged: (e) => emit(state.copyWith(unreadMessageCount: e.count)),
      );
    });
  }
}
