import 'package:freezed_annotation/freezed_annotation.dart';

part 'tasks_event.freezed.dart';

@freezed
class TasksEvent with _$TasksEvent {
  const factory TasksEvent.loadTasks() = _LoadTasks;
  const factory TasksEvent.claimTask(String id) = _ClaimTask;
}
