// lib/features/shell/presentation/bloc/shell_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shell_event.freezed.dart';

@freezed
class ShellEvent with _$ShellEvent {
  const factory ShellEvent.tabChanged(int index) = _TabChanged;
  const factory ShellEvent.unreadCountChanged(int count) = _UnreadCountChanged;
}
