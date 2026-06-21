// lib/features/shell/presentation/bloc/shell_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shell_state.freezed.dart';

@freezed
class ShellState with _$ShellState {
  const factory ShellState({
    @Default(0) int currentIndex,
    @Default(0) int unreadMessageCount,
    @Default(false) bool hasLiveNotification,
  }) = _ShellState;
}
