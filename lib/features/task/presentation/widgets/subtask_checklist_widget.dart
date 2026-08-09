import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/subtask_cubit.dart';
import '../cubit/subtask_state.dart';

class SubtaskChecklistWidget extends StatefulWidget {
  final int taskId;
  final String? taskClientUuid;

  const SubtaskChecklistWidget({
    super.key,
    required this.taskId,
    this.taskClientUuid,
  });

  @override
  State<SubtaskChecklistWidget> createState() => _SubtaskChecklistWidgetState();
}

class _SubtaskChecklistWidgetState extends State<SubtaskChecklistWidget> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<SubtaskCubit>().loadSubtasks(widget.taskId);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleAddSubtask() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      context.read<SubtaskCubit>().addSubtask(
            taskId: widget.taskId,
            title: text,
            taskClientUuid: widget.taskClientUuid,
          );
      _textController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<SubtaskCubit, SubtaskState>(
      builder: (context, state) {
        if (state is SubtaskLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        if (state is SubtaskError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Failed to load subtasks: ${state.message}',
              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            ),
          );
        }

        final subtasks = (state is SubtaskLoaded) ? state.subtasks : [];
        final completedCount = (state is SubtaskLoaded) ? state.completedCount : 0;
        final totalCount = (state is SubtaskLoaded) ? state.totalCount : 0;
        final progress = (state is SubtaskLoaded) ? state.progress : 0.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Checklist',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (totalCount > 0)
                  Text(
                    '$completedCount of $totalCount completed',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color ?? Colors.grey,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (totalCount > 0) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress == 1.0 ? Colors.green : theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: subtasks.length,
              itemBuilder: (context, index) {
                final subtask = subtasks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: subtask.isCompleted,
                          onChanged: (_) {
                            context.read<SubtaskCubit>().toggleSubtaskCompletion(
                                  subtask.id,
                                  widget.taskId,
                                );
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          subtask.title,
                          style: TextStyle(
                            fontSize: 14,
                            decoration: subtask.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: subtask.isCompleted
                                ? Colors.grey
                                : theme.textTheme.bodyLarge?.color,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                        onPressed: () {
                          context.read<SubtaskCubit>().deleteSubtask(
                                subtask.id,
                                widget.taskId,
                              );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Add a subtask...',
                      hintStyle: const TextStyle(fontSize: 13),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.dividerColor,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => _handleAddSubtask(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _handleAddSubtask,
                  icon: const Icon(Icons.add_circle_outline),
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
