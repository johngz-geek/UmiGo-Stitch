import 'package:equatable/equatable.dart';

enum TaskType { daily, weekly }

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final int totalSteps;
  final int currentSteps;
  final int rewardCoins;
  final bool isCompleted;
  final bool isClaimed;
  final TaskType taskType;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.totalSteps,
    required this.currentSteps,
    required this.rewardCoins,
    this.isCompleted = false,
    this.isClaimed = false,
    this.taskType = TaskType.daily,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    int? totalSteps,
    int? currentSteps,
    int? rewardCoins,
    bool? isCompleted,
    bool? isClaimed,
    TaskType? taskType,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      totalSteps: totalSteps ?? this.totalSteps,
      currentSteps: currentSteps ?? this.currentSteps,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      isCompleted: isCompleted ?? this.isCompleted,
      isClaimed: isClaimed ?? this.isClaimed,
      taskType: taskType ?? this.taskType,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        totalSteps,
        currentSteps,
        rewardCoins,
        isCompleted,
        isClaimed,
        taskType,
      ];
}
