import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/task_entity.dart';

part 'tasks_state.freezed.dart';

@freezed
class TasksState with _$TasksState {
  const factory TasksState({
    @Default(false) bool isLoading,
    @Default([]) List<TaskEntity> tasks,
    @Default('') String errorMessage,
  }) = _TasksState;
}
