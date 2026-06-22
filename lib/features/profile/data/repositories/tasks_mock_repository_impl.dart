import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/tasks_repository.dart';

@LazySingleton(as: TasksRepository)
class TasksMockRepositoryImpl implements TasksRepository {
  final List<TaskEntity> _tasks = [
    const TaskEntity(
      id: 'task_1',
      title: 'Complete Profile',
      description: 'Fill out all profile fields and add an avatar.',
      totalSteps: 5,
      currentSteps: 5,
      rewardCoins: 100,
      isCompleted: true,
      isClaimed: false,
      taskType: TaskType.daily,
    ),
    const TaskEntity(
      id: 'task_2',
      title: 'Daily Login',
      description: 'Log in to UmiGo for 7 consecutive days.',
      totalSteps: 7,
      currentSteps: 3,
      rewardCoins: 50,
      isCompleted: false,
      isClaimed: false,
      taskType: TaskType.daily,
    ),
    const TaskEntity(
      id: 'task_3',
      title: 'Make a Friend',
      description: 'Add 3 new friends from the Discover page.',
      totalSteps: 3,
      currentSteps: 1,
      rewardCoins: 150,
      isCompleted: false,
      isClaimed: false,
      taskType: TaskType.daily,
    ),
    const TaskEntity(
      id: 'weekly_1',
      title: 'Join a Voice Room',
      description: 'Participate in any live voice room for 10 minutes.',
      totalSteps: 10,
      currentSteps: 10,
      rewardCoins: 200,
      isCompleted: true,
      isClaimed: true,
      taskType: TaskType.weekly,
    ),
    const TaskEntity(
      id: 'weekly_2',
      title: 'Send Gifts',
      description: 'Send 5 gifts to other users.',
      totalSteps: 5,
      currentSteps: 2,
      rewardCoins: 120,
      isCompleted: false,
      isClaimed: false,
      taskType: TaskType.weekly,
    ),
    const TaskEntity(
      id: 'weekly_3',
      title: 'Share a Moment',
      description: 'Post your first moment to the community.',
      totalSteps: 1,
      currentSteps: 0,
      rewardCoins: 80,
      isCompleted: false,
      isClaimed: false,
      taskType: TaskType.weekly,
    ),
  ];

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return Right(List.unmodifiable(_tasks));
  }

  @override
  Future<Either<Failure, TaskEntity>> claimTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      return const Left(ServerFailure(message: 'Task not found'));
    }
    final task = _tasks[index];
    if (!task.isCompleted) {
      return const Left(ServerFailure(message: 'Task not completed'));
    }
    if (task.isClaimed) {
      return const Left(ServerFailure(message: 'Reward already claimed'));
    }
    final updated = task.copyWith(isClaimed: true);
    _tasks[index] = updated;
    return Right(updated);
  }
}
