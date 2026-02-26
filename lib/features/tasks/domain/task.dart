import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';
part 'task.g.dart';

@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String description,
    required String status,
    required DateTime dueDate,
  }) = _Task;
  // status: 'pending', 'in_progress', 'completed'

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
