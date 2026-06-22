import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/tasks_repository.dart';
import 'tasks_event.dart';
import 'tasks_state.dart';

@injectable
class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TasksRepository _tasksRepository;

  TasksBloc({
    required TasksRepository tasksRepository,
  })  : _tasksRepository = tasksRepository,
        super(const TasksState()) {
    on<TasksEvent>(_onEvent);
  }

  Future<void> _onEvent(TasksEvent event, Emitter<TasksState> emit) async {
    await event.map(
      loadTasks: (_) async => _onLoadTasks(emit),
      claimTask: (e) async => _onClaimTask(e.id, emit),
    );
  }

  Future<void> _onLoadTasks(Emitter<TasksState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _tasksRepository.getTasks();
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (tasks) => emit(state.copyWith(isLoading: false, tasks: tasks)),
    );
  }

  Future<void> _onClaimTask(String id, Emitter<TasksState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));
    final result = await _tasksRepository.claimTask(id);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (_) async {
        final tasksResult = await _tasksRepository.getTasks();
        tasksResult.fold(
          (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
          (tasks) => emit(state.copyWith(isLoading: false, tasks: tasks)),
        );
      },
    );
  }
}
